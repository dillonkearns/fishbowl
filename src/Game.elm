module Game exposing
    ( Action(..)
    , Clock(..)
    , Game
    , Job(..)
    , LastTurn
    , Mode(..)
    , Offer
    , Phase(..)
    , Player
    , PlayerId
    , Room
    , Solved
    , Stage(..)
    , Taken
    , TeamId
    , Theft
    , Turn
    , Word
    , WordId
    , apply
    , awards
    , canStartDeep
    , canStartThings
    , captain
    , crownAfter
    , dareWinner
    , daringTeam
    , emblemCount
    , freeEmblem
    , isHost
    , isRunning
    , mayDare
    , mayShowOff
    , namer
    , newRoom
    , painter
    , remainingMs
    , roundScore
    , stealRestMs
    , suggestedPlayer
    , takenEmblems
    , teamScore
    , tick
    , toJudge
    , turnLengthMs
    , turnOf
    , upForGrabs
    , whoIsUp
    , winners
    )

{-| The room and the rules of Fishbowl, with no effects. The rules of Things and
Deep Down are in their own modules; this one passes their actions along. Everything a phone can ask for is an
`Action`, and `apply` decides whether that phone may do it.

There are no dead ends: every stage has an action that leaves it, and a host can
undo, reopen, or skip past anything.

-}

import Awards exposing (Award)
import Crown exposing (Crown)
import Dares
import Deep
import Dict exposing (Dict)
import Hats exposing (Hat)
import Random
import Random.List
import Rides exposing (Ride)
import Set exposing (Set)
import TeamColor exposing (TeamColor)
import Things


type alias PlayerId =
    Int


type alias TeamId =
    Int


type alias WordId =
    Int


{-| Sessions are plain strings here so that the rules stay free of Lamdera types.
-}
type alias Session =
    String


type alias Player =
    { name : String
    , emblem : Int
    , team : TeamId
    , session : Session
    , words : List String
    , finalized : Bool

    -- When they first had all their words in. It stays when they go back to
    -- change one, so a second thought doesn't cost anybody their captaincy.
    , finishedAt : Maybe Int
    , cluesGiven : Int

    -- Games won in this room, before the one being played.
    , wins : Int

    -- Times they have made their creature show off, and when they last did.
    , shows : Int
    , showedAt : Int

    -- What they were called at the end of the last game that got that far.
    , title : Maybe Awards.Title

    -- What is on their head, and when they last got it from the bowl or by
    -- stealing it. `robbed` is who last took a hat from them, until they steal
    -- one themselves.
    , hat : Maybe Hat
    , hatAt : Int
    , hatMoves : Int
    , stoleAt : Int
    , robbed : Maybe { by : PlayerId, hat : Hat }
    }


{-| The latest hat to be stolen in the lobby.
-}
type alias Theft =
    { thief : PlayerId, victim : PlayerId, hat : Hat }


type alias Word =
    { text : String, by : PlayerId }


type alias Room =
    { code : String
    , createdAt : Int
    , mode : Mode
    , hosts : Set Session
    , wordsPerPlayer : Int

    -- Goes up each time everyone starts over with new words, so that a phone
    -- that slept through it knows to forget the old ones.
    , wordSet : Int
    , teamNames : List String
    , teamBehindStarts : Bool
    , players : Dict PlayerId Player
    , nextPlayerId : PlayerId
    , phase : Phase
    , history : List Game
    , seed : Random.Seed

    -- Prompts this room has played, so that a second game brings new ones.
    , promptsSeen : Set String

    -- For whoever last won a game of Things, who may have left since.
    , crown : Maybe Crown

    -- The same for the words in Deep Down, and how many points win it.
    , pairsSeen : Set String
    , firstTo : Int
    , theft : Maybe Theft
    , thefts : Int
    , rides : Dict TeamId Ride

    -- One for each team, all different, in the same order as the names.
    , colors : List TeamColor
    }


type Mode
    = Fishbowl
    | Things
    | DeepDown


type Phase
    = Lobby
    | Playing Game
    | PlayingThings Things.Game
    | PlayingDeep Deep.Game


type alias Game =
    { round : Int
    , words : Dict WordId Word
    , bowl : List WordId
    , solved : List Solved
    , adjustments : Dict TeamId Int
    , upTeam : TeamId

    -- Somebody chosen to go next, instead of whoever the app would suggest.
    , upNext : Maybe PlayerId
    , nextTurnMs : Int
    , turnCount : Int
    , lastTurn : Maybe LastTurn
    , stage : Stage

    -- How long each word has been on the clue giver's phone, over all rounds,
    -- and what the clock said when the word in play came up.
    , wordTimes : Dict WordId Int
    , wordSince : Int

    -- What the clock said when the turn started, moved along with any time added
    -- since, so that it tells how much of the turn has been played.
    , turnFrom : Int
    , skips : Dict PlayerId Int

    -- Three dares for the next turn, the one the other team put forward, and
    -- every one somebody took, the latest first.
    , dares : List String
    , offer : Maybe Offer
    , taken : List Taken
    }


{-| Nobody has answered this yet, so it can still change.
-}
type alias Offer =
    { dare : String, points : Int, from : TeamId }


{-| The points go to `team` if the dare was `kept`, and otherwise to `from`. Until
the room has decided they go to nobody. It covers the rest of that round, or less
if time runs out first.
-}
type alias Taken =
    { dare : String, points : Int, from : TeamId, team : TeamId, player : Maybe PlayerId, turn : Int, round : Int, kept : Maybe Bool }


{-| `by` gave the clues. When the app saw it happen, `ms` is how long the word
had been in play in all, `into` is how far into the turn it was, and `left` is
what was left on the clock.
-}
type alias Solved =
    { word : WordId, team : TeamId, round : Int, turn : Int, by : Maybe PlayerId, ms : Maybe Int, into : Maybe Int, left : Maybe Int }


{-| The turn that just ended, kept so that a disputed call can be fixed.
-}
type alias LastTurn =
    { turn : Turn, inPlay : Maybe WordId, round : Int }


type Stage
    = Between
    | Ready Turn
    | Guessing Turn
    | RoundBreak Turn
      -- The bowl is empty for the last time, with a dare still to judge.
    | LastDare
    | Over


type alias Turn =
    { id : Int
    , session : Session
    , player : Maybe PlayerId
    , team : TeamId
    , clock : Clock
    }


type Clock
    = Running Int
    | Paused Int


type Action
    = ChooseMode Mode
    | SwitchTo Mode
    | InThings Things.Action
    | InDeep Deep.Action
    | SetFirstTo Int
    | Join String Int
    | Rename PlayerId String
    | SetEmblem PlayerId Int
    | SetWord PlayerId Int String
    | Finalize PlayerId
    | Unfinalize PlayerId
    | RemovePlayer PlayerId
    | CarryOnAs PlayerId
    | MovePlayer PlayerId TeamId
    | ShuffleTeams
    | SetTeamCount Int
    | RenameTeam TeamId String
    | LetTeamBehindStart Bool
    | ShowOff PlayerId
    | StealHat PlayerId PlayerId
    | PickRide TeamId Ride
    | PickColor TeamId TeamColor
    | SetWordsPerPlayer Int
    | StartGame
    | ClaimClues
    | PickClueGiver PlayerId
    | ReleaseClues
    | StartClock
    | OfferDare String Int
    | WithdrawDare
    | TakeDare
    | JudgeDare Bool
    | Guessed WordId
    | Skip WordId
    | UndoGuess
    | Pause
    | Resume
    | AdjustTime Int
    | EndTurn
    | ReopenTurn
    | CountInPlay
    | TakeBack WordId
    | SetUpTeam TeamId
    | AdjustScore TeamId Int
    | NextRound
    | RestartRound
    | Undo
    | BackToLobby
    | PlayAgain
    | MakeHost PlayerId
    | BecomeHost


turnLengthMs : Int
turnLengthMs =
    60000


emblemCount : Int
emblemCount =
    20


newRoom : { code : String, now : Int, session : Session } -> Room
newRoom { code, now, session } =
    { code = code
    , createdAt = now
    , mode = Fishbowl
    , hosts = Set.singleton session
    , wordsPerPlayer = 3
    , wordSet = 1
    , teamNames = List.take 2 TeamColor.all |> List.map TeamColor.name
    , teamBehindStarts = False
    , players = Dict.empty
    , nextPlayerId = 1
    , phase = Lobby
    , history = []
    , seed = Random.initialSeed now
    , promptsSeen = Set.empty
    , crown = Nothing
    , pairsSeen = Set.empty
    , firstTo = 10
    , theft = Nothing
    , thefts = 0
    , rides = Dict.empty
    , colors = List.take 2 TeamColor.all
    }


type alias Context =
    { now : Int, session : Session, hostHere : Bool, here : List Session }


{-| Do what a phone asked, if it is allowed to. Anything not allowed, or that no
longer makes sense by the time it arrives, leaves the room as it was.
-}
apply : Context -> Action -> Room -> Room
apply ctx action room =
    let
        asHost : (Room -> Room) -> Room
        asHost change =
            if isHost ctx.session room then
                change room

            else
                room

        asOwner : PlayerId -> (Player -> Player) -> Room
        asOwner id change =
            case Dict.get id room.players of
                Just player ->
                    if player.session == ctx.session || isHost ctx.session room then
                        { room | players = Dict.insert id (change player) room.players }

                    else
                        room

                Nothing ->
                    room

        -- Words stay secret, even from the host.
        asWriter : PlayerId -> (Player -> Player) -> Room
        asWriter id change =
            case ( room.phase, Dict.get id room.players ) of
                ( Lobby, Just player ) ->
                    if player.session == ctx.session then
                        { room | players = Dict.insert id (change player) room.players }

                    else
                        room

                _ ->
                    room

        inGame : (Game -> Room) -> Room
        inGame change =
            case room.phase of
                Playing game ->
                    change game

                _ ->
                    room

        hostInGame : (Game -> Room) -> Room
        hostInGame change =
            if isHost ctx.session room then
                inGame change

            else
                room

        withTurn : (Game -> Turn -> Room) -> Room
        withTurn change =
            inGame
                (\game ->
                    case turnOf game.stage of
                        Just turn ->
                            if turn.session == ctx.session || isHost ctx.session room then
                                change game turn

                            else
                                room

                        Nothing ->
                            room
                )

        withClueGiver : (Game -> Turn -> Room) -> Room
        withClueGiver change =
            inGame
                (\game ->
                    case turnOf game.stage of
                        Just turn ->
                            if turn.session == ctx.session then
                                change game turn

                            else
                                room

                        Nothing ->
                            room
                )

        withLastTurn : (Game -> LastTurn -> Room) -> Room
        withLastTurn change =
            inGame
                (\game ->
                    case game.lastTurn of
                        Just last ->
                            if (last.turn.session == ctx.session || isHost ctx.session room) && game.stage == Between then
                                change game last

                            else
                                room

                        Nothing ->
                            room
                )

        -- With the dare that was taken, if there was one.
        startClock : Maybe Offer -> Game -> Turn -> Room
        startClock dare game turn =
            let
                begin settled =
                    remember game
                        { room
                            | phase =
                                Playing
                                    { settled
                                        | stage = Guessing { turn | clock = Running (ctx.now + remainingMs ctx.now turn.clock) }
                                        , lastTurn = Nothing
                                        , upNext = Nothing
                                        , nextTurnMs = turnLengthMs
                                        , wordSince = remainingMs ctx.now turn.clock
                                        , offer = Nothing
                                    }
                        }
            in
            case game.stage of
                Ready _ ->
                    let
                        -- Time's up for arguing about the last one.
                        settled =
                            settle True game
                    in
                    begin
                        { settled
                            | turnFrom = remainingMs ctx.now turn.clock
                            , taken =
                                case dare of
                                    Just offer ->
                                        { dare = offer.dare
                                        , points = offer.points
                                        , from = offer.from
                                        , team = turn.team
                                        , player = turn.player
                                        , turn = turn.id
                                        , round = game.round
                                        , kept = Nothing
                                        }
                                            :: settled.taken

                                    Nothing ->
                                        settled.taken
                        }

                RoundBreak _ ->
                    begin game

                _ ->
                    room
    in
    case action of
        ChooseMode mode ->
            asHost
                (\r ->
                    if r.phase == Lobby then
                        { r | mode = mode }

                    else
                        r
                )

        SwitchTo mode ->
            asHost
                (\r ->
                    case r.phase of
                        Playing _ ->
                            freshLobby { r | mode = mode }

                        _ ->
                            -- Any words were written before this game, so they
                            -- haven't been played yet.
                            backToLobby { r | mode = mode }
                )

        InThings thing ->
            onThings
                (Things.apply
                    { session = ctx.session, isHost = isHost ctx.session room, players = room.players }
                    thing
                )
                room

        InDeep move ->
            onDeep
                (Deep.apply
                    { now = ctx.now, session = ctx.session, isHost = isHost ctx.session room, players = room.players, firstTo = room.firstTo }
                    move
                )
                room

        SetFirstTo points ->
            asHost (\r -> { r | firstTo = clamp 4 30 points })

        Join rawName emblem ->
            join ctx.session (cleanName rawName) emblem room

        Rename id rawName ->
            if cleanName rawName == "" then
                room

            else
                asOwner id (\player -> { player | name = cleanName rawName })

        SetEmblem id emblem ->
            if List.member emblem (takenEmblems room) then
                room

            else
                asOwner id
                    (\player ->
                        { player
                            | emblem = emblem
                            , hat =
                                if player.hat == Hats.homeOf player.emblem then
                                    Hats.homeOf emblem

                                else
                                    player.hat
                        }
                    )

        SetWord id index text ->
            if index < 0 || index >= room.wordsPerPlayer then
                room

            else
                asWriter id
                    (\player ->
                        if player.finalized then
                            player

                        else
                            { player | words = setAt index (String.left 60 text) (padWords room.wordsPerPlayer player.words) }
                    )

        Finalize id ->
            asWriter id
                (\player ->
                    if isComplete room.wordsPerPlayer player then
                        { player | finalized = True, finishedAt = Just (Maybe.withDefault ctx.now player.finishedAt) }

                    else
                        { player | finalized = False }
                )
                |> coverHead ctx.now id
                |> launch

        Unfinalize id ->
            asWriter id (\player -> { player | finalized = False })

        RemovePlayer id ->
            asHost
                (\r ->
                    let
                        players =
                            Dict.remove id r.players
                    in
                    forgetThefts id { r | players = players }
                        |> onThings (Things.forget id players)
                        |> regroup
                )

        CarryOnAs id ->
            case Dict.get id room.players of
                Just player ->
                    if List.member player.session (ctx.session :: ctx.here) then
                        room

                    else
                        carryOn { id = id, from = player.session, to = ctx.session } room

                Nothing ->
                    room

        MovePlayer id team ->
            asHost
                (\r ->
                    if team >= 0 && team < List.length r.teamNames then
                        launch { r | players = Dict.update id (Maybe.map (\p -> { p | team = team })) r.players } |> regroup

                    else
                        r
                )

        ShuffleTeams ->
            asHost (shuffleTeams >> launch >> regroup)

        SetTeamCount count ->
            asHost (setTeamCount (clamp 2 4 count) >> launch >> regroup)

        RenameTeam team name ->
            let
                onTheTeam =
                    room.phase == Lobby && (Dict.values room.players |> List.any (\p -> p.session == ctx.session && p.team == team))
            in
            if (isHost ctx.session room || onTheTeam) && cleanName name /= "" then
                { room | teamNames = setAt team (cleanName name) room.teamNames }

            else
                room

        LetTeamBehindStart on ->
            asHost (\r -> { r | teamBehindStarts = on })

        ShowOff id ->
            case Dict.get id room.players of
                Just player ->
                    if player.session == ctx.session && ctx.now - player.showedAt >= showOffRestMs && mayShowOff player room then
                        { room | players = Dict.insert id { player | shows = player.shows + 1, showedAt = ctx.now } room.players }

                    else
                        room

                Nothing ->
                    room

        StealHat thief victim ->
            case ( Dict.get thief room.players, Dict.get victim room.players ) of
                ( Just taker, Just owner ) ->
                    if taker.session == ctx.session && canSteal ctx.now room taker owner then
                        stealHat ctx.now ( thief, taker ) ( victim, owner ) room

                    else
                        room

                _ ->
                    room

        PickRide team ride ->
            if mayDecide ctx PicksRide team room && not (List.member ride (Dict.values room.rides)) then
                { room | rides = Dict.insert team ride room.rides }

            else
                room

        PickColor team color ->
            if mayDecide ctx PicksColor team room && not (List.member color room.colors) then
                paint team color room

            else
                room

        SetWordsPerPlayer count ->
            asHost
                (\r ->
                    let
                        wanted =
                            clamp 1 10 count
                    in
                    { r
                        | wordsPerPlayer = wanted
                        , players = Dict.map (\_ p -> { p | finalized = p.finalized && isComplete wanted p }) r.players
                    }
                )

        StartGame ->
            asHost
                (\r ->
                    case r.mode of
                        Fishbowl ->
                            startGame r

                        Things ->
                            if r.phase == Lobby then
                                startThings r

                            else
                                r

                        DeepDown ->
                            if r.phase == Lobby then
                                startDeep r

                            else
                                r
                )

        ClaimClues ->
            inGame (claim ctx room)

        PickClueGiver id ->
            inGame
                (\game ->
                    case ( game.stage, Dict.get id room.players ) of
                        ( Between, Just player ) ->
                            if player.team == game.upTeam then
                                { room | phase = Playing { game | upNext = Just id } }

                            else
                                room

                        ( Ready turn, Just player ) ->
                            if turn.session == ctx.session then
                                { room
                                    | phase =
                                        Playing
                                            { game
                                                | upTeam = player.team
                                                , upNext = Just id
                                                , offer =
                                                    if player.team == game.upTeam then
                                                        game.offer

                                                    else
                                                        Nothing
                                                , stage = Ready { turn | player = Just id, team = player.team }
                                            }
                                }

                            else
                                room

                        _ ->
                            room
                )

        ReleaseClues ->
            withTurn
                (\game _ ->
                    case game.stage of
                        Ready _ ->
                            { room | phase = Playing { game | stage = Between } }

                        _ ->
                            room
                )

        StartClock ->
            withClueGiver (startClock Nothing)

        OfferDare dare points ->
            inGame
                (\game ->
                    case daringTeam room game of
                        Just team ->
                            if mayDare ctx.session room game && List.member dare game.dares && points >= 1 && points <= Dares.mostPoints then
                                { room | phase = Playing { game | offer = Just { dare = dare, points = points, from = team } } }

                            else
                                room

                        Nothing ->
                            room
                )

        WithdrawDare ->
            inGame
                (\game ->
                    if mayDare ctx.session room game then
                        { room | phase = Playing { game | offer = Nothing } }

                    else
                        room
                )

        TakeDare ->
            withClueGiver
                (\game turn ->
                    case ( game.stage, game.offer ) of
                        ( Ready _, Just offer ) ->
                            startClock (Just offer) game turn

                        _ ->
                            room
                )

        JudgeDare kept ->
            inGame
                (\game ->
                    if guessingTurn game.stage == Nothing && toJudge game /= Nothing then
                        remember game
                            { room
                                | phase =
                                    Playing
                                        (settle kept
                                            { game
                                                | stage =
                                                    if game.stage == LastDare then
                                                        Over

                                                    else
                                                        game.stage
                                            }
                                        )
                            }

                    else
                        room
                )

        Guessed word ->
            withClueGiver (guessed ctx.now word room)

        Skip word ->
            withClueGiver
                (\game turn ->
                    case ( game.stage, game.bowl ) of
                        ( Guessing _, first :: rest ) ->
                            if first == word then
                                let
                                    timed =
                                        timeWord ctx.now turn game
                                in
                                { room
                                    | phase =
                                        Playing
                                            { timed
                                                | bowl = rest ++ [ first ]
                                                , skips =
                                                    case turn.player of
                                                        Just id ->
                                                            Dict.update id (Maybe.withDefault 0 >> (+) 1 >> Just) game.skips

                                                        Nothing ->
                                                            game.skips
                                            }
                                }

                            else
                                room

                        _ ->
                            room
                )

        UndoGuess ->
            withClueGiver
                (\game turn ->
                    case room.history of
                        previous :: _ ->
                            if Maybe.map .id (guessingTurn previous.stage) == Just turn.id then
                                undo ctx.now game room

                            else
                                room

                        [] ->
                            room
                )

        Pause ->
            withTurn
                (\game turn ->
                    { room | phase = Playing { game | stage = mapTurn (\t -> { t | clock = Paused (remainingMs ctx.now turn.clock) }) game.stage } }
                )

        Resume ->
            withTurn
                (\game turn ->
                    case ( game.stage, turn.clock ) of
                        ( Guessing _, Paused left ) ->
                            if left > 0 then
                                { room | phase = Playing { game | stage = Guessing { turn | clock = Running (ctx.now + left) } } }

                            else
                                room

                        _ ->
                            room
                )

        AdjustTime delta ->
            hostInGame
                (\game ->
                    let
                        shift clock =
                            case clock of
                                Running end ->
                                    Running (end + delta)

                                Paused left ->
                                    Paused (max 0 (left + delta))
                    in
                    { room
                        | phase =
                            Playing
                                (case turnOf game.stage of
                                    Just turn ->
                                        let
                                            added =
                                                remainingMs ctx.now (shift turn.clock) - remainingMs ctx.now turn.clock
                                        in
                                        { game
                                            | stage = mapTurn (\t -> { t | clock = shift t.clock }) game.stage
                                            , wordSince = game.wordSince + added
                                            , turnFrom = game.turnFrom + added
                                        }

                                    Nothing ->
                                        { game | nextTurnMs = max 5000 (game.nextTurnMs + delta) }
                                )
                    }
                )

        EndTurn ->
            withTurn
                (\game turn ->
                    case game.stage of
                        Ready _ ->
                            { room | phase = Playing { game | stage = Between } }

                        _ ->
                            endTurn (timeWord ctx.now turn game) turn (remember game room)
                )

        ReopenTurn ->
            if isHost ctx.session room then
                withLastTurn
                    (\game last ->
                        if last.round == game.round then
                            remember game
                                { room
                                    | phase =
                                        Playing
                                            { game
                                                | stage = Guessing (setClock (Paused 15000) last.turn)
                                                , upTeam = last.turn.team
                                                , lastTurn = Nothing
                                                , taken =
                                                    List.map
                                                        (\dare ->
                                                            if dare.turn == last.turn.id then
                                                                { dare | kept = Nothing }

                                                            else
                                                                dare
                                                        )
                                                        game.taken
                                                , wordSince = 15000
                                                , turnFrom = 15000 + playedBy last.turn.id game
                                                , bowl =
                                                    case last.inPlay of
                                                        Just word ->
                                                            word :: List.filter ((/=) word) game.bowl

                                                        Nothing ->
                                                            game.bowl
                                            }
                                    , players = countClue -1 last.turn.player room.players
                                }

                        else
                            room
                    )

            else
                room

        CountInPlay ->
            withLastTurn
                (\game last ->
                    case last.inPlay of
                        Just word ->
                            if List.member word game.bowl && last.round == game.round then
                                remember game
                                    { room
                                        | phase =
                                            Playing
                                                (refillIfEmpty room
                                                    { game
                                                        | bowl = List.filter ((/=) word) game.bowl
                                                        , solved = { word = word, team = last.turn.team, round = game.round, turn = last.turn.id, by = last.turn.player, ms = Nothing, into = Nothing, left = Nothing } :: game.solved
                                                        , lastTurn = Just { last | inPlay = Nothing }
                                                    }
                                                )
                                    }
                                    |> shuffleBowl

                            else
                                room

                        Nothing ->
                            room
                )

        TakeBack word ->
            withLastTurn
                (\game last ->
                    if last.round == game.round && List.any (\s -> s.word == word && s.round == game.round && s.turn == last.turn.id) game.solved then
                        remember game
                            { room
                                | phase =
                                    Playing
                                        { game
                                            | bowl = word :: game.bowl
                                            , solved = List.filter (\s -> not (s.word == word && s.round == game.round)) game.solved
                                        }
                            }
                            |> shuffleBowl

                    else
                        room
                )

        SetUpTeam team ->
            hostInGame
                (\game ->
                    if game.stage == Between && team >= 0 && team < List.length room.teamNames then
                        { room | phase = Playing { game | upTeam = team, upNext = Nothing, offer = Nothing } }

                    else
                        room
                )

        AdjustScore team delta ->
            hostInGame
                (\game ->
                    remember game
                        { room | phase = Playing { game | adjustments = Dict.update team (Maybe.withDefault 0 >> (+) delta >> Just) game.adjustments } }
                )

        NextRound ->
            hostInGame
                (\game ->
                    remember game
                        { room
                            | phase =
                                Playing
                                    (if game.stage == LastDare then
                                        settle True { game | stage = Over }

                                     else if game.round >= 3 then
                                        finish game

                                     else
                                        openRound room { game | stage = Between, lastTurn = Nothing }
                                    )
                        }
                        |> shuffleBowl
                        |> dealDares
                )

        RestartRound ->
            hostInGame
                (\game ->
                    remember game
                        { room
                            | phase =
                                Playing
                                    { game
                                        | bowl = Dict.keys game.words
                                        , solved = List.filter (\s -> s.round /= game.round) game.solved
                                        , taken = List.filter (\dare -> dare.round /= game.round) game.taken
                                        , stage = Between
                                        , lastTurn = Nothing
                                    }
                        }
                        |> shuffleBowl
                        |> dealDares
                )

        Undo ->
            asHost
                (\r ->
                    case r.phase of
                        Playing game ->
                            undo ctx.now game r

                        PlayingThings _ ->
                            onThings (Things.undo r.players) r

                        PlayingDeep _ ->
                            onDeep Deep.undo r

                        Lobby ->
                            r
                )

        BackToLobby ->
            asHost backToLobby

        PlayAgain ->
            asHost
                (\r ->
                    case r.phase of
                        PlayingThings _ ->
                            -- There is nothing to prepare, so go straight to a prompt.
                            startThings (backToLobby r)

                        PlayingDeep _ ->
                            startDeep (backToLobby r)

                        _ ->
                            freshLobby r
                )

        MakeHost id ->
            asHost
                (\r ->
                    case Dict.get id r.players of
                        Just player ->
                            { r | hosts = Set.insert player.session r.hosts }

                        Nothing ->
                            r
                )

        BecomeHost ->
            if ctx.hostHere then
                room

            else
                { room | hosts = Set.insert ctx.session room.hosts }



-- THINGS


onThings : (Things.Game -> Things.Game) -> Room -> Room
onThings change room =
    case room.phase of
        PlayingThings game ->
            { room | phase = PlayingThings (change game) }

        _ ->
            room


onDeep : (Deep.Game -> Deep.Game) -> Room -> Room
onDeep change room =
    case room.phase of
        PlayingDeep game ->
            { room | phase = PlayingDeep (change game) }

        _ ->
            room


{-| People have come, gone or changed teams.
-}
regroup : Room -> Room
regroup room =
    onDeep (Deep.regroup room.players) room


{-| Somebody's phone died, so they pick up another one. Everything they had comes
along, and so does the job their old phone was doing for them.
-}
carryOn : { id : PlayerId, from : Session, to : Session } -> Room -> Room
carryOn { id, from, to } room =
    let
        handOver player session =
            if player == Just id && session == Just from then
                Just to

            else
                session

        always change game =
            { game | state = change game.state, history = List.map change game.history }
    in
    { room
        | players = Dict.update id (Maybe.map (\p -> { p | session = to })) room.players
        , hosts =
            if Set.member from room.hosts then
                Set.insert to room.hosts

            else
                room.hosts
        , phase =
            case room.phase of
                Playing game ->
                    Playing
                        { game
                            | stage =
                                mapTurn
                                    (\turn -> { turn | session = handOver turn.player (Just turn.session) |> Maybe.withDefault turn.session })
                                    game.stage
                        }

                PlayingThings game ->
                    PlayingThings (always (\state -> { state | judgeSession = handOver state.judge state.judgeSession }) game)

                PlayingDeep game ->
                    PlayingDeep (always (\state -> { state | hiderSession = handOver state.hider state.hiderSession }) game)

                Lobby ->
                    Lobby
    }


{-| Whoever is winning, once a game is over. Nobody is before that.
-}
winners : Room -> List PlayerId
winners room =
    case room.phase of
        Playing game ->
            let
                scores =
                    List.indexedMap (\team _ -> ( team, teamScore team game )) room.teamNames

                best =
                    List.map Tuple.second scores |> List.maximum |> Maybe.withDefault 0
            in
            if game.stage == Over && best > 0 then
                Dict.filter (\_ p -> List.member ( p.team, best ) scores) room.players |> Dict.keys

            else
                []

        PlayingThings game ->
            if game.state.stage == Things.Over then
                Dict.keys room.players
                    |> List.map (\id -> { id = id, points = Dict.get id game.state.points |> Maybe.withDefault 0 })
                    |> Things.leader
                    |> List.filter (\p -> p.points > 0)
                    |> List.map .id

            else
                []

        PlayingDeep game ->
            if game.state.stage == Deep.Over then
                Dict.filter (\_ p -> List.member p.team (Deep.leaders game.state)) room.players |> Dict.keys

            else
                []

        Lobby ->
            []


{-| Who has the crown once this game is done with. Only Things is for it, because
teams win the others and there is one crown.
-}
crownAfter : Room -> Maybe Crown
crownAfter room =
    case room.phase of
        PlayingThings _ ->
            Crown.after (winners room) room.crown

        _ ->
            room.crown


{-| Everybody's title, once a game is over.
-}
awards : Room -> List Award
awards room =
    case room.phase of
        Playing game ->
            if game.stage == Over then
                Awards.fishbowl room.players game

            else
                []

        PlayingThings game ->
            if game.state.stage == Things.Over then
                Awards.things room.players game.state

            else
                []

        PlayingDeep game ->
            if game.state.stage == Deep.Over then
                Awards.deep room.players game.state

            else
                []

        Lobby ->
            []


canStartThings : Int -> Bool
canStartThings people =
    people >= Things.fewestPlayers


startThings : Room -> Room
startThings room =
    if canStartThings (Dict.size room.players) then
        let
            ( seed, next ) =
                Random.step Random.independentSeed room.seed
        in
        { room | seed = next, history = [], phase = PlayingThings (Things.start room.promptsSeen seed room.players) }

    else
        room



-- DEEP DOWN


canStartDeep : List { p | team : TeamId } -> Bool
canStartDeep =
    Deep.canStart


{-| A team whose captain picked a ride for Fishbowl keeps it. The rest get one.
-}
startDeep : Room -> Room
startDeep room =
    if canStartDeep (Dict.values room.players) then
        let
            ( seed, next ) =
                Random.step Random.independentSeed room.seed
        in
        launch { room | seed = next, history = [], phase = PlayingDeep (Deep.start room.pairsSeen seed room.players) }

    else
        room



-- HATS


{-| Long enough for the room to see who did it.
-}
stealRestMs : Int
stealRestMs =
    4000


{-| Anybody can be robbed, but only somebody whose words are in can do it.
-}
canSteal : Int -> Room -> Player -> Player -> Bool
canSteal now room thief victim =
    (room.phase == Lobby)
        && (room.mode == Fishbowl)
        && thief.finalized
        && (now - thief.stoleAt >= stealRestMs)
        && (victim.hat /= Nothing)
        && (victim.hat /= thief.hat)


{-| The thief's old hat lands on the victim.
-}
stealHat : Int -> ( PlayerId, Player ) -> ( PlayerId, Player ) -> Room -> Room
stealHat now ( thief, taker ) ( victim, owner ) room =
    case owner.hat of
        Just hat ->
            { room
                | players =
                    room.players
                        |> Dict.insert thief { taker | hat = Just hat, hatAt = now, hatMoves = taker.hatMoves + 1, stoleAt = now, robbed = Nothing }
                        |> Dict.insert victim { owner | hat = taker.hat, hatAt = now, hatMoves = owner.hatMoves + 1, robbed = Just { by = thief, hat = hat } }
                , theft = Just { thief = thief, victim = victim, hat = hat }
                , thefts = room.thefts + 1
            }

        Nothing ->
            room


{-| A bare head gets a hat out of the bowl once the words are in, one that
nobody is wearing if there is one left.
-}
coverHead : Int -> PlayerId -> Room -> Room
coverHead now id room =
    case Dict.get id room.players of
        Just player ->
            if player.finalized && player.hat == Nothing then
                let
                    worn =
                        Dict.values room.players |> List.filterMap .hat

                    spare =
                        List.filter (\option -> not (List.member option worn)) Hats.all

                    ( ( hat, _ ), seed ) =
                        Random.step
                            (Random.List.choose
                                (if List.isEmpty spare then
                                    Hats.all

                                 else
                                    spare
                                )
                            )
                            room.seed
                in
                { room | seed = seed, players = Dict.insert id { player | hat = hat, hatAt = now, hatMoves = player.hatMoves + 1 } room.players }

            else
                room

        Nothing ->
            room


forgetThefts : PlayerId -> Room -> Room
forgetThefts id room =
    { room
        | theft =
            case room.theft of
                Just theft ->
                    if theft.thief == id || theft.victim == id then
                        Nothing

                    else
                        room.theft

                Nothing ->
                    Nothing
        , players =
            Dict.map
                (\_ p ->
                    if Maybe.map .by p.robbed == Just id then
                        { p | robbed = Nothing }

                    else
                        p
                )
                room.players
    }



-- RIDES


{-| What there is to decide about a team, in the order the jobs are given out.
-}
type Job
    = PicksRide
    | PicksColor
    | PicksName


{-| Which one to finish gets a job: first, second and third, counting from 0.
The last one never gets any, so that nobody has to wait for them. On a team of
three the second does the rest, and on a team of two the first does it all.
-}
turnFor : Job -> Int -> Int
turnFor job size =
    let
        wanted =
            case job of
                PicksRide ->
                    0

                PicksColor ->
                    1

                PicksName ->
                    2
    in
    min wanted (max 0 (size - 2))


{-| Everybody on the team who has finished their words, first one first. Working
it out from who is on the team means the jobs are always with the right people,
whoever moves or leaves.
-}
finishers : TeamId -> Room -> List PlayerId
finishers team room =
    Dict.toList room.players
        |> List.filterMap
            (\( id, player ) ->
                if player.team == team then
                    Maybe.map (\finished -> ( finished, id )) player.finishedAt

                else
                    Nothing
            )
        |> List.sort
        |> List.map Tuple.second


whoHas : Job -> TeamId -> Room -> Maybe PlayerId
whoHas job team room =
    finishers team room |> List.drop (turnFor job (teamSize team room)) |> List.head


{-| Picks the ride.
-}
captain : TeamId -> Room -> Maybe PlayerId
captain =
    whoHas PicksRide


{-| Picks the color.
-}
painter : TeamId -> Room -> Maybe PlayerId
painter =
    whoHas PicksColor


{-| Picks the name, though anybody on the team can change it.
-}
namer : TeamId -> Room -> Maybe PlayerId
namer =
    whoHas PicksName


mayDecide : Context -> Job -> TeamId -> Room -> Bool
mayDecide ctx job team room =
    (room.phase == Lobby)
        && (room.mode == Fishbowl)
        && (whoHas job team room
                |> Maybe.andThen (\id -> Dict.get id room.players)
                |> Maybe.map (\player -> player.session == ctx.session)
                |> Maybe.withDefault False
           )


{-| A team nobody has named is called after its color, so the name comes along.
-}
paint : TeamId -> TeamColor -> Room -> Room
paint team color room =
    let
        rename old called =
            if called == TeamColor.name old then
                TeamColor.name color

            else
                called
    in
    { room
        | colors = setAt team color room.colors
        , teamNames =
            List.map2 Tuple.pair room.colors room.teamNames
                |> List.indexedMap
                    (\index ( old, called ) ->
                        if index == team then
                            rename old called

                        else
                            called
                    )
    }


{-| What the next one on the team to finish will get to decide.
-}
upForGrabs : TeamId -> Room -> List Job
upForGrabs team room =
    List.filter (\job -> turnFor job (teamSize team room) == List.length (finishers team room)) [ PicksRide, PicksColor, PicksName ]


{-| Give a ride to every team that should have one by now: those with a captain,
and everybody once a game is on. It is one nobody else has, and the captain can
swap it, so a captain who has already put their phone down isn't holding
anything up.
-}
launch : Room -> Room
launch room =
    let
        fits team =
            team < List.length room.teamNames

        ready team =
            not (Dict.member team room.rides) && (room.phase /= Lobby || captain team room /= Nothing)

        give team r =
            let
                spare =
                    List.filter (\option -> not (List.member option (Dict.values r.rides))) Rides.all

                ( ( ride, _ ), seed ) =
                    Random.step (Random.List.choose spare) r.seed
            in
            { r | seed = seed, rides = Dict.update team (always ride) r.rides }
    in
    List.range 0 (List.length room.teamNames - 1)
        |> List.filter ready
        |> List.foldl give { room | rides = Dict.filter (\team _ -> fits team) room.rides }



-- LOBBY


{-| Keep the words, drop the game. A finished game counts towards the night.
-}
backToLobby : Room -> Room
backToLobby room =
    let
        titles =
            awards room |> List.map (\award -> ( award.player, award.title )) |> Dict.fromList
    in
    { room
        | phase = Lobby
        , history = []
        , theft = Nothing
        , players =
            Dict.map
                (\id p ->
                    { p
                        | cluesGiven = 0
                        , robbed = Nothing
                        , wins =
                            if List.member id (winners room) then
                                p.wins + 1

                            else
                                p.wins
                        , title =
                            case Dict.get id titles of
                                Just title ->
                                    Just title

                                Nothing ->
                                    p.title
                    }
                )
                room.players
        , rides =
            case room.phase of
                PlayingDeep _ ->
                    -- Rides that nobody chose were only for that game.
                    Dict.filter (\team _ -> captain team room /= Nothing) room.rides

                _ ->
                    room.rides
        , pairsSeen =
            case room.phase of
                PlayingDeep game ->
                    game.seen

                _ ->
                    room.pairsSeen
        , crown = crownAfter room
        , promptsSeen =
            case room.phase of
                PlayingThings game ->
                    game.seen

                _ ->
                    room.promptsSeen
    }


{-| Everyone writes new words.
-}
freshLobby : Room -> Room
freshLobby room =
    let
        lobby =
            backToLobby room
    in
    { lobby
        | wordSet = lobby.wordSet + 1
        , rides = Dict.empty
        , players = Dict.map (\_ p -> { p | words = [], finalized = False, finishedAt = Nothing }) lobby.players
    }


join : Session -> String -> Int -> Room -> Room
join session name wantedEmblem room =
    let
        alreadyHere =
            Dict.values room.players |> List.any (\p -> p.session == session && p.name == name)

        smallestTeam =
            List.range 0 (List.length room.teamNames - 1)
                |> List.map (\team -> ( teamSize team room, team ))
                |> List.minimum
                |> Maybe.map Tuple.second
                |> Maybe.withDefault 0
    in
    if name == "" || alreadyHere then
        room

    else
        { room
            | nextPlayerId = room.nextPlayerId + 1
            , players =
                Dict.insert room.nextPlayerId
                    { name = name
                    , emblem = freeEmblem (takenEmblems room) wantedEmblem
                    , team = smallestTeam
                    , session = session
                    , words = []
                    , finalized = False
                    , finishedAt = Nothing
                    , cluesGiven = 0
                    , wins = 0
                    , shows = 0
                    , showedAt = 0
                    , title = Nothing
                    , hat = Hats.homeOf (freeEmblem (takenEmblems room) wantedEmblem)
                    , hatAt = 0
                    , hatMoves = 0
                    , stoleAt = 0
                    , robbed = Nothing
                    }
                    room.players
        }


{-| The creature asked for, or the next one nobody has. With more people than
creatures they start to repeat.
-}
freeEmblem : List Int -> Int -> Int
freeEmblem taken wanted =
    let
        start =
            modBy emblemCount wanted
    in
    List.range 0 (emblemCount - 1)
        |> List.map (\step -> modBy emblemCount (start + step))
        |> List.filter (\emblem -> not (List.member emblem taken))
        |> List.head
        |> Maybe.withDefault start


takenEmblems : Room -> List Int
takenEmblems room =
    Dict.values room.players |> List.map .emblem


teamSize : TeamId -> Room -> Int
teamSize team room =
    Dict.values room.players |> List.filter (\p -> p.team == team) |> List.length


shuffleTeams : Room -> Room
shuffleTeams room =
    let
        ( order, seed ) =
            Random.step (Random.List.shuffle (Dict.keys room.players)) room.seed

        teamCount =
            List.length room.teamNames

        teams =
            List.indexedMap (\i id -> ( id, modBy teamCount i )) order |> Dict.fromList
    in
    { room
        | seed = seed
        , players = Dict.map (\id p -> { p | team = Dict.get id teams |> Maybe.withDefault p.team }) room.players
    }


setTeamCount : Int -> Room -> Room
setTeamCount count room =
    let
        spare =
            List.filter (\color -> not (List.member color room.colors)) TeamColor.all
    in
    { room
        | teamNames = List.take count (room.teamNames ++ List.map TeamColor.name spare)
        , colors = List.take count (room.colors ++ spare)
        , players =
            Dict.map
                (\_ p ->
                    if p.team >= count then
                        { p | team = modBy count p.team }

                    else
                        p
                )
                room.players
        , phase =
            case room.phase of
                Playing game ->
                    Playing { game | upTeam = modBy count game.upTeam, offer = Nothing }

                other ->
                    other
    }


isComplete : Int -> Player -> Bool
isComplete wanted player =
    List.length (writtenWords wanted player) == wanted


writtenWords : Int -> Player -> List String
writtenWords wanted player =
    List.take wanted player.words |> List.map String.trim |> List.filter ((/=) "")


padWords : Int -> List String -> List String
padWords wanted words =
    words ++ List.repeat (wanted - List.length words) ""


setAt : Int -> a -> List a -> List a
setAt index value =
    List.indexedMap
        (\i old ->
            if i == index then
                value

            else
                old
        )


cleanName : String -> String
cleanName =
    String.words >> String.join " " >> String.left 20



-- PLAY


startGame : Room -> Room
startGame room =
    let
        words =
            Dict.toList room.players
                |> List.concatMap (\( id, p ) -> List.map (\text -> { text = text, by = id }) (writtenWords room.wordsPerPlayer p))
                |> List.indexedMap (\i word -> ( i + 1, word ))
                |> Dict.fromList
    in
    if room.phase /= Lobby || Dict.isEmpty words then
        room

    else
        (shuffleBowl >> launch >> dealDares)
            { room
                | history = []
                , phase =
                    Playing
                        { round = 1
                        , words = words
                        , bowl = Dict.keys words
                        , solved = []
                        , adjustments = Dict.empty
                        , upTeam = nextTeam -1 room
                        , upNext = Nothing
                        , nextTurnMs = turnLengthMs
                        , turnCount = 0
                        , lastTurn = Nothing
                        , stage = Between
                        , wordTimes = Dict.empty
                        , wordSince = turnLengthMs
                        , turnFrom = turnLengthMs
                        , skips = Dict.empty
                        , dares = []
                        , offer = Nothing
                        , taken = []
                        }
            }


{-| Anyone may pick up the clues between turns, or replace a phone that has not
started yet. Once the clock has started only a host may move the turn.
-}
claim : Context -> Room -> Game -> Room
claim ctx room game =
    let
        fresh =
            { room
                | phase =
                    Playing
                        { game
                            | turnCount = game.turnCount + 1
                            , stage =
                                Ready
                                    { id = game.turnCount + 1
                                    , session = ctx.session

                                    -- The person every screen says is up.
                                    , player = whoIsUp room game
                                    , team = game.upTeam
                                    , clock = Paused game.nextTurnMs
                                    }
                        }
            }
    in
    case game.stage of
        Between ->
            fresh

        Ready _ ->
            fresh

        LastDare ->
            room

        Over ->
            room

        _ ->
            if isHost ctx.session room then
                { room | phase = Playing { game | stage = mapTurn (\t -> { t | session = ctx.session }) game.stage } }

            else
                room


guessed : Int -> WordId -> Room -> Game -> Turn -> Room
guessed now word room game turn =
    case ( game.stage, game.bowl ) of
        ( Guessing _, first :: rest ) ->
            if first /= word then
                room

            else
                let
                    timed =
                        timeWord now turn game

                    scored =
                        { timed
                            | bowl = rest
                            , solved =
                                { word = word
                                , team = turn.team
                                , round = game.round
                                , turn = turn.id
                                , by = turn.player
                                , ms = Dict.get word timed.wordTimes
                                , into = Just (max 0 (game.turnFrom - left))
                                , left = Just left
                                }
                                    :: game.solved
                        }

                    left =
                        remainingMs now turn.clock

                    remembered =
                        remember game room
                in
                if not (List.isEmpty rest) then
                    { remembered | phase = Playing scored }

                else if game.round >= 3 then
                    { remembered
                        | phase = Playing (finish scored)
                        , players = countClue 1 turn.player room.players
                    }

                else if left < 1000 || room.teamBehindStarts then
                    endTurn scored turn remembered

                else
                    shuffleBowl
                        { remembered
                            | phase = Playing (refillIfEmpty room { scored | stage = RoundBreak { turn | clock = Paused left } })
                        }

        _ ->
            room


endTurn : Game -> Turn -> Room -> Room
endTurn game turn room =
    (shuffleBowl >> dealDares)
        { room
            | players = countClue 1 turn.player room.players
            , phase =
                Playing
                    (refillIfEmpty room
                        { game
                            | stage = Between
                            , upTeam = nextTeam turn.team room
                            , nextTurnMs = turnLengthMs
                            , lastTurn =
                                Just
                                    { turn = turn
                                    , round = game.round
                                    , inPlay =
                                        case game.stage of
                                            Guessing _ ->
                                                List.head game.bowl

                                            _ ->
                                                Nothing
                                    }
                        }
                    )
        }


{-| The last word is out, but a dare can still change who wins.
-}
finish : Game -> Game
finish game =
    { game
        | lastTurn = Nothing
        , stage =
            if toJudge game == Nothing then
                Over

            else
                LastDare
    }


{-| An empty bowl means the round is done: move on with every word back in.
-}
refillIfEmpty : Room -> Game -> Game
refillIfEmpty room game =
    if not (List.isEmpty game.bowl) then
        game

    else if game.round >= 3 then
        finish game

    else
        openRound room game


{-| Every word goes back in. The team that's up stays up, unless the room chose
to let whoever is behind go first.
-}
openRound : Room -> Game -> Game
openRound room game =
    let
        count =
            List.length room.teamNames

        inTurn =
            List.range 0 (count - 1)
                |> List.map (\step -> modBy count (game.upTeam + step))
                |> List.filter (\team -> teamSize team room > 0)

        fewest =
            List.map (\team -> teamScore team game) inTurn |> List.minimum |> Maybe.withDefault 0
    in
    { game
        | round = game.round + 1
        , bowl = Dict.keys game.words
        , upTeam =
            if room.teamBehindStarts then
                List.filter (\team -> teamScore team game == fewest) inTurn |> List.head |> Maybe.withDefault game.upTeam

            else
                game.upTeam
    }


{-| How far into a turn its last word was.
-}
playedBy : Int -> Game -> Int
playedBy turn game =
    List.filter (\s -> s.turn == turn) game.solved |> List.filterMap .into |> List.maximum |> Maybe.withDefault 0


{-| Put the time since the word in play came up on its tally. This follows the
turn's clock, so pauses and added time don't count.
-}
timeWord : Int -> Turn -> Game -> Game
timeWord now turn game =
    let
        left =
            remainingMs now turn.clock
    in
    case ( game.stage, game.bowl ) of
        ( Guessing _, word :: _ ) ->
            { game
                | wordTimes = Dict.update word (Maybe.withDefault 0 >> (+) (max 0 (game.wordSince - left)) >> Just) game.wordTimes
                , wordSince = left
            }

        _ ->
            game


shuffleBowl : Room -> Room
shuffleBowl room =
    case room.phase of
        Playing game ->
            let
                ( bowl, seed ) =
                    Random.step (Random.List.shuffle game.bowl) room.seed
            in
            { room | seed = seed, phase = Playing { game | bowl = bowl } }

        _ ->
            room


{-| The next team after this one that has anybody on it.
-}
nextTeam : TeamId -> Room -> TeamId
nextTeam team room =
    let
        count =
            List.length room.teamNames
    in
    List.range 1 count
        |> List.map (\step -> modBy count (team + step))
        |> List.filter (\candidate -> teamSize candidate room > 0)
        |> List.head
        |> Maybe.withDefault (modBy count (team + 1))


countClue : Int -> Maybe PlayerId -> Dict PlayerId Player -> Dict PlayerId Player
countClue delta player players =
    case player of
        Just id ->
            Dict.update id (Maybe.map (\p -> { p | cluesGiven = max 0 (p.cluesGiven + delta) })) players

        Nothing ->
            players


{-| End any turn whose time is up. There is a short grace period, because phones
hide the word at zero but a tap made just before may still be on its way.
-}
tick : Int -> Room -> Room
tick now room =
    case room.phase of
        Playing game ->
            case game.stage of
                Guessing turn ->
                    case turn.clock of
                        Running end ->
                            if now >= end + graceMs then
                                endTurn (timeWord now turn game) turn (remember game room)

                            else
                                room

                        Paused _ ->
                            room

                _ ->
                    room

        _ ->
            room


{-| Long enough to see a creature do its thing before it can go again.
-}
showOffRestMs : Int
showOffRestMs =
    3000


graceMs : Int
graceMs =
    600



-- DARES


{-| The next team up does the daring, so that with more than two teams it goes
round. There is nobody to do it if everybody is on one team.
-}
daringTeam : Room -> Game -> Maybe TeamId
daringTeam room game =
    let
        next =
            nextTeam game.upTeam room
    in
    if next == game.upTeam || teamSize next room == 0 then
        Nothing

    else
        Just next


{-| Between turns, from a phone on the team doing the daring, or from the shared
screen: that is the host's, or one that nobody plays on.
-}
mayDare : Session -> Room -> Game -> Bool
mayDare session room game =
    let
        teamsHere =
            Dict.values room.players |> List.filter (\p -> p.session == session) |> List.map .team
    in
    case daringTeam room game of
        Just team ->
            (game.stage == Between) && (isHost session room || List.isEmpty teamsHere || List.member team teamsHere)

        Nothing ->
            False


{-| The dare the room still has to decide about. There is never more than one,
because starting the next turn settles it.
-}
toJudge : Game -> Maybe Taken
toJudge game =
    List.filter (\dare -> dare.kept == Nothing) game.taken |> List.head


settle : Bool -> Game -> Game
settle kept game =
    { game | taken = List.map (\dare -> { dare | kept = Just (Maybe.withDefault kept dare.kept) }) game.taken }


{-| Who has the points for a dare, once that's decided.
-}
dareWinner : Taken -> Maybe TeamId
dareWinner dare =
    Maybe.map
        (\kept ->
            if kept then
                dare.team

            else
                dare.from
        )
        dare.kept


{-| Three new dares for the next turn.
-}
dealDares : Room -> Room
dealDares room =
    case room.phase of
        Playing game ->
            let
                ( dares, seed ) =
                    Random.step (Dares.deal { round = game.round, last = game.dares, taken = List.map .dare game.taken }) room.seed
            in
            { room | seed = seed, phase = Playing { game | dares = dares, offer = Nothing } }

        _ ->
            room



-- UNDO


remember : Game -> Room -> Room
remember game room =
    { room | history = List.take 60 (game :: room.history) }


{-| Step back once. Within the same turn the clock is left alone, since taking
back a tap should not hand back time. Stepping back into a turn that has ended
brings it back paused, with enough time to be useful.
-}
undo : Int -> Game -> Room -> Room
undo now game room =
    case room.history of
        [] ->
            room

        previous :: older ->
            let
                restored =
                    case ( guessingTurn previous.stage, turnOf game.stage ) of
                        ( Just before, Just turn ) ->
                            if before.id == turn.id then
                                { previous | stage = Guessing { before | clock = turn.clock, session = turn.session } }

                            else
                                pausedAgain before previous

                        ( Just before, Nothing ) ->
                            pausedAgain before previous

                        _ ->
                            { previous | turnCount = game.turnCount }

                pausedAgain turn old =
                    let
                        left =
                            max 10000 (remainingMs now turn.clock)
                    in
                    { old
                        | stage = Guessing { turn | clock = Paused left }
                        , turnCount = game.turnCount
                        , wordSince = left
                        , turnFrom = left + playedBy turn.id old
                    }

                turnWasCounted =
                    case previous.stage of
                        Ready _ ->
                            False

                        _ ->
                            turnOf game.stage == Nothing && turnOf previous.stage /= Nothing
            in
            { room
                | history = older
                , phase = Playing restored
                , players =
                    if turnWasCounted then
                        countClue -1 (turnOf previous.stage |> Maybe.andThen .player) room.players

                    else
                        room.players
            }



-- READING


isHost : Session -> Room -> Bool
isHost session room =
    Set.member session room.hosts


isRunning : Room -> Bool
isRunning room =
    case room.phase of
        Playing game ->
            case Maybe.map .clock (guessingTurn game.stage) of
                Just (Running _) ->
                    True

                _ ->
                    False

        _ ->
            False


remainingMs : Int -> Clock -> Int
remainingMs now clock =
    case clock of
        Running end ->
            max 0 (end - now)

        Paused left ->
            left


suggestedPlayer : TeamId -> Room -> Maybe PlayerId
suggestedPlayer team room =
    Dict.toList room.players
        |> List.filter (\( _, p ) -> p.team == team)
        |> List.sortBy (\( id, p ) -> ( p.cluesGiven, id ))
        |> List.head
        |> Maybe.map Tuple.first


{-| Whoever was chosen, as long as they are still on the team that's up.
-}
whoIsUp : Room -> Game -> Maybe PlayerId
whoIsUp room game =
    case Maybe.andThen (\id -> Dict.get id room.players |> Maybe.map (Tuple.pair id)) game.upNext of
        Just ( id, player ) ->
            if player.team == game.upTeam then
                Just id

            else
                suggestedPlayer game.upTeam room

        Nothing ->
            suggestedPlayer game.upTeam room


{-| At any time, unless their own team is busy guessing.
-}
mayShowOff : Player -> Room -> Bool
mayShowOff player room =
    case room.phase of
        Playing game ->
            Maybe.map .team (guessingTurn game.stage) /= Just player.team

        _ ->
            True


roundScore : TeamId -> Int -> Game -> Int
roundScore team round game =
    List.filter (\s -> s.team == team && s.round == round) game.solved |> List.length


teamScore : TeamId -> Game -> Int
teamScore team game =
    (List.filter (\s -> s.team == team) game.solved |> List.length)
        + (Dict.get team game.adjustments |> Maybe.withDefault 0)
        + (List.filter (\dare -> dareWinner dare == Just team) game.taken |> List.map .points |> List.sum)


turnOf : Stage -> Maybe Turn
turnOf stage =
    case stage of
        Between ->
            Nothing

        Ready turn ->
            Just turn

        Guessing turn ->
            Just turn

        RoundBreak turn ->
            Just turn

        LastDare ->
            Nothing

        Over ->
            Nothing


guessingTurn : Stage -> Maybe Turn
guessingTurn stage =
    case stage of
        Guessing turn ->
            Just turn

        _ ->
            Nothing


mapTurn : (Turn -> Turn) -> Stage -> Stage
mapTurn change stage =
    case stage of
        Between ->
            Between

        Ready turn ->
            Ready (change turn)

        Guessing turn ->
            Guessing (change turn)

        RoundBreak turn ->
            RoundBreak (change turn)

        LastDare ->
            LastDare

        Over ->
            Over


setClock : Clock -> Turn -> Turn
setClock clock turn =
    { turn | clock = clock }
