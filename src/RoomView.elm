module RoomView exposing
    ( Boat
    , Crowning
    , Dare
    , DareTable
    , GameView
    , LastTurnView
    , Mine
    , Moment(..)
    , Person
    , RoomView
    , Score
    , TurnView
    , crowned
    , forPhone
    , inLobby
    )

{-| What one phone gets to know about the room. The word in play goes only to
the phone giving clues, and only while its clock is running, so nothing secret
can leak to another screen.
-}

import Awards exposing (Award, Title)
import Crown
import DeepView exposing (DeepView)
import Dict
import Game exposing (Clock(..), Mode, Phase(..), PlayerId, Room, Stage(..), Taken, TeamId, Theft, Turn, WordId)
import Hats exposing (Hat(..))
import Intro
import Rides exposing (Ride)
import Set exposing (Set)
import Story
import TeamColor exposing (TeamColor)
import ThingsView exposing (ThingsView)


type alias RoomView =
    { code : String
    , mode : Mode
    , serverNow : Int
    , isHost : Bool
    , hostHere : Bool

    -- A TV or laptop is showing this room, so nobody needs the host's phone for that.
    , sharedScreen : Bool
    , wordsPerPlayer : Int
    , wordSet : Int
    , teamNames : List String
    , teamBehindStarts : Bool

    -- Somebody has won a game here before this one.
    , wonBefore : Bool
    , mine : List Mine
    , people : List Person
    , canUndo : Bool

    -- The latest stolen hat, and how many there have been.
    , theft : Maybe Theft
    , thefts : Int
    , fleet : List Boat

    -- Everybody's title, once the game is over.
    , awards : List Award

    -- What the end of a game of Things does to the crown.
    , crowning : Maybe Crowning
    , game : Maybe GameView
    , things : Maybe ThingsView
    , deep : Maybe DeepView

    -- How many points win a game of Deep Down.
    , firstTo : Int
    }


{-| `on` is who wears it from now on. `from` is who has to give it up, and the hat
they have underneath. `takes` is False for a champ who keeps it.
-}
type alias Crowning =
    { on : PlayerId, takes : Bool, from : Maybe { id : PlayerId, hat : Maybe Hat }, line : String }


{-| One for each team. The captain picks the ride, the painter the color and the
namer the name, and it can be one person. The ride turns up with the captain.
`upForGrabs` is what the next one to finish gets to pick.
-}
type alias Boat =
    { team : TeamId
    , color : TeamColor
    , ride : Maybe Ride
    , captain : Maybe PlayerId
    , painter : Maybe PlayerId
    , namer : Maybe PlayerId
    , upForGrabs : List Game.Job
    }


type alias Mine =
    { id : PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Hat
    , words : List String
    , finalized : Bool

    -- When they last stole a hat, by the server's clock.
    , stoleAt : Int
    , robbed : Maybe { by : PlayerId, hat : Hat }
    , mayShowOff : Bool
    }


type alias Person =
    { id : PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Hat

    -- Their hat arrived after they last showed off, so that is what to play.
    , hatIsNews : Bool
    , hatMoves : Int
    , team : TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Title
    }


type alias GameView =
    { round : Int
    , wordsLeft : Int
    , wordsTotal : Int
    , scores : List Score
    , upTeam : TeamId
    , suggested : Maybe PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView

    -- What was just played, up to when time ran out or the bowl did.
    , played : Maybe { player : Maybe PlayerId, team : TeamId, words : Int }

    -- Something true about whoever is up next.
    , intro : Maybe String

    -- Everybody's points after each turn, once the game is over.
    , history : List Story.Point
    , moment : Moment
    , dares : Maybe DareTable
    , dareInPlay : Maybe Dare
    , toJudge : Maybe Dare

    -- What the room decided about the turn that just ended.
    , judged : Maybe { dare : Dare, kept : Bool }
    }


{-| What the team that's waiting can dare the one that's up to do.
-}
type alias DareTable =
    { from : TeamId
    , options : List String
    , mayOffer : Bool
    , offer : Maybe { text : String, points : Int }
    }


type alias Dare =
    { text : String, points : Int, from : TeamId, team : TeamId, player : Maybe PlayerId }


{-| `gained` came from the turn being played, or else the one that just ended.
`fromDares` is how much of that was for a dare, and `dares` is what dares have
brought in all game. `ledBefore` is about the time before that turn.
-}
type alias Score =
    { team : TeamId, rounds : List Int, corrections : Int, dares : Int, total : Int, gained : Int, fromDares : Int, ledBefore : Bool }


type alias LastTurnView =
    { team : TeamId
    , player : Maybe PlayerId
    , guessed : List { id : WordId, text : String }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    , remark : Maybe Award
    }


type Moment
    = BetweenTurns
    | GettingReady TurnView
    | Guessing TurnView
    | BetweenRounds TurnView
    | SettlingTheLastDare
    | GameOver


type alias TurnView =
    { mine : Bool
    , player : Maybe PlayerId
    , team : TeamId
    , clock : Clock
    , word : Maybe { id : WordId, text : String }
    , canUndoGuess : Bool
    }


forPhone : { now : Int, session : String, here : Set String, sharedScreen : Bool } -> Room -> RoomView
forPhone { now, session, here, sharedScreen } room =
    let
        winners =
            Game.winners room

        -- The crown goes over whatever hat they have, and only for Things.
        hatOf id p =
            if room.mode == Game.Things && Maybe.map .on room.crown == Just id then
                Just Crown

            else
                p.hat
    in
    { code = room.code
    , mode = room.mode
    , serverNow = now
    , isHost = Game.isHost session room
    , hostHere = not (Set.isEmpty (Set.intersect here room.hosts))
    , sharedScreen = sharedScreen
    , wordsPerPlayer = room.wordsPerPlayer
    , wordSet = room.wordSet
    , teamNames = room.teamNames
    , teamBehindStarts = room.teamBehindStarts
    , wonBefore = Dict.values room.players |> List.any (\p -> p.wins > 0)
    , mine =
        Dict.toList room.players
            |> List.filter (\( _, p ) -> p.session == session)
            |> List.map
                (\( id, p ) ->
                    { id = id
                    , name = p.name
                    , emblem = p.emblem
                    , hat = hatOf id p
                    , words = List.take room.wordsPerPlayer (p.words ++ List.repeat room.wordsPerPlayer "")
                    , finalized = p.finalized
                    , stoleAt = p.stoleAt
                    , robbed = p.robbed
                    , mayShowOff = Game.mayShowOff p room
                    }
                )
    , people =
        Dict.toList room.players
            |> List.map
                (\( id, p ) ->
                    { id = id
                    , name = p.name
                    , emblem = p.emblem
                    , hat = hatOf id p
                    , hatIsNews = p.hatAt > p.showedAt
                    , hatMoves = p.hatMoves
                    , team = p.team
                    , finalized = p.finalized
                    , here = Set.member p.session here
                    , isHost = Game.isHost p.session room
                    , wins =
                        if List.member id winners then
                            p.wins + 1

                        else
                            p.wins
                    , shows = p.shows
                    , title = p.title
                    }
                )
    , canUndo = not (List.isEmpty room.history)
    , theft = room.theft
    , thefts = room.thefts
    , fleet =
        List.indexedMap
            (\team color ->
                { team = team
                , color = color
                , ride = Dict.get team room.rides
                , captain = Game.captain team room
                , painter = Game.painter team room
                , namer = Game.namer team room
                , upForGrabs = Game.upForGrabs team room
                }
            )
            room.colors
    , awards = Game.awards room
    , crowning = crowningAfter room winners
    , game =
        case room.phase of
            Playing game ->
                Just (gameView session room game)

            _ ->
                Nothing
    , things =
        case room.phase of
            PlayingThings game ->
                Just (ThingsView.forPhone session room.players (Maybe.map .on room.crown) game)

            _ ->
                Nothing
    , deep =
        case room.phase of
            PlayingDeep game ->
                Just (DeepView.forPhone { session = session, teams = List.length room.teamNames, firstTo = room.firstTo } room.players game)

            _ ->
                Nothing
    , firstTo = room.firstTo
    }


crowningAfter : Room -> List PlayerId -> Maybe Crowning
crowningAfter room winners =
    let
        nameOf id =
            Dict.get id room.players |> Maybe.map .name

        about crown line =
            { on = crown.on
            , takes = Maybe.map .on room.crown /= Just crown.on
            , from =
                room.crown
                    |> Maybe.andThen
                        (\old ->
                            if old.on == crown.on then
                                Nothing

                            else
                                Dict.get old.on room.players |> Maybe.map (\p -> { id = old.on, hat = p.hat })
                        )
            , line = line
            }
    in
    case room.phase of
        Game.PlayingThings _ ->
            Maybe.map2 about (Game.crownAfter room) (Crown.news nameOf winners room.crown)

        _ ->
            Nothing


{-| The room once the crown has moved. Until then the old champ still has it, so
that nobody can tell who won before the scores have been counted.
-}
crowned : RoomView -> RoomView
crowned room =
    case room.crowning of
        Just { on, from } ->
            { room | people = List.map (swapHat on from) room.people, mine = List.map (swapHat on from) room.mine }

        Nothing ->
            room


swapHat : PlayerId -> Maybe { id : PlayerId, hat : Maybe Hat } -> { a | id : PlayerId, hat : Maybe Hat } -> { a | id : PlayerId, hat : Maybe Hat }
swapHat on from somebody =
    if somebody.id == on then
        { somebody | hat = Just Crown }

    else if Maybe.map .id from == Just somebody.id then
        { somebody | hat = Maybe.andThen .hat from }

    else
        somebody


gameView : String -> Room -> Game.Game -> GameView
gameView session room game =
    let
        latestTurn =
            case game.lastTurn of
                Just last ->
                    Just last.turn.id

                Nothing ->
                    Game.turnOf game.stage |> Maybe.map .id

        history =
            Story.history
                { teams = List.length room.teamNames
                , turns = game.turnCount
                , corrections = Dict.toList game.adjustments
                , solved =
                    List.map (\s -> { turn = s.turn, round = s.round, team = s.team }) game.solved
                        ++ List.concatMap
                            (\dare ->
                                case Game.dareWinner dare of
                                    Just team ->
                                        List.repeat dare.points { turn = dare.turn, round = dare.round, team = team }

                                    Nothing ->
                                        []
                            )
                            game.taken
                }

        fromDares team dares =
            List.filter (\dare -> Game.dareWinner dare == Just team) dares |> List.map .points |> List.sum

        thisTurn =
            List.filter (\dare -> Just dare.turn == latestTurn) game.taken

        dareTable team =
            { from = team
            , options = game.dares
            , mayOffer = Game.mayDare session room game
            , offer = Maybe.map (\offer -> { text = offer.dare, points = offer.points }) game.offer
            }

        guessing =
            case game.stage of
                Game.Guessing _ ->
                    True

                _ ->
                    False
    in
    { round = game.round
    , wordsLeft = List.length game.bowl
    , wordsTotal = Dict.size game.words
    , scores =
        List.indexedMap
            (\team _ ->
                { team = team
                , rounds = List.map (\round -> Game.roundScore team round game) [ 1, 2, 3 ]
                , corrections = Dict.get team game.adjustments |> Maybe.withDefault 0
                , dares = fromDares team game.taken
                , total = Game.teamScore team game
                , gained = List.filter (\s -> Just s.turn == latestTurn && s.team == team) game.solved |> List.length |> (+) (fromDares team thisTurn)
                , fromDares = fromDares team thisTurn
                , ledBefore = Story.isLedBefore (Maybe.withDefault 0 latestTurn) team history
                }
            )
            room.teamNames
    , upTeam = game.upTeam
    , suggested = Game.whoIsUp room game
    , nextTurnMs = game.nextTurnMs
    , last =
        Maybe.map
            (\last ->
                let
                    canFix =
                        last.turn.session == session || Game.isHost session room

                    -- It's a memory game, so the words only go to phones that
                    -- can still put one back.
                    hidden word =
                        if canFix && last.round == game.round then
                            word

                        else
                            { word | text = "" }
                in
                { team = last.turn.team
                , player = last.turn.player
                , guessed =
                    List.filter (\s -> s.turn == last.turn.id && s.round == last.round) game.solved
                        |> List.reverse
                        |> List.filterMap (\s -> wordView game s.word)
                        |> List.map hidden
                , canFix = canFix
                , wordInPlay = last.inPlay /= Nothing
                , sameRound = last.round == game.round
                , remark = Awards.ofTurn last.turn.id room.players game
                }
            )
            game.lastTurn
    , played =
        let
            wordsIn turn round =
                List.filter (\s -> s.turn == turn && s.round == round) game.solved |> List.length

            played turn round =
                Just { player = turn.player, team = turn.team, words = wordsIn turn.id round }
        in
        case ( game.stage, game.lastTurn, game.solved ) of
            ( RoundBreak turn, _, _ ) ->
                played turn (game.round - 1)

            ( LastDare, _, final :: _ ) ->
                Just { player = final.by, team = final.team, words = wordsIn final.turn final.round }

            ( _, Just last, _ ) ->
                played last.turn last.round

            _ ->
                Nothing
    , intro =
        Game.whoIsUp room game
            |> Maybe.andThen (\id -> Dict.get id room.players |> Maybe.map (\player -> Intro.fact id player game))
    , history =
        if game.stage == Over then
            history

        else
            []
    , moment =
        case game.stage of
            Between ->
                BetweenTurns

            Ready turn ->
                GettingReady (turnView session room game turn)

            Game.Guessing turn ->
                Guessing (turnView session room game turn)

            RoundBreak turn ->
                BetweenRounds (turnView session room game turn)

            LastDare ->
                SettlingTheLastDare

            Over ->
                GameOver
    , dares =
        if List.isEmpty game.dares then
            Nothing

        else
            case ( Game.daringTeam room game, game.stage ) of
                ( Just team, Between ) ->
                    Just (dareTable team)

                ( Just team, Ready _ ) ->
                    Just (dareTable team)

                _ ->
                    Nothing
    , dareInPlay =
        if guessing then
            List.filter (\dare -> dare.round == game.round && dare.kept == Nothing) thisTurn |> List.head |> Maybe.map dareView

        else
            Nothing
    , toJudge =
        if guessing then
            Nothing

        else
            Game.toJudge game |> Maybe.map dareView
    , judged =
        if guessing then
            Nothing

        else
            List.head thisTurn |> Maybe.andThen (\dare -> Maybe.map (\kept -> { dare = dareView dare, kept = kept }) dare.kept)
    }


dareView : Taken -> Dare
dareView dare =
    { text = dare.dare, points = dare.points, from = dare.from, team = dare.team, player = dare.player }


turnView : String -> Room -> Game.Game -> Turn -> TurnView
turnView session room game turn =
    let
        mine =
            turn.session == session
    in
    { mine = mine
    , player = turn.player
    , team = turn.team
    , clock = turn.clock
    , word =
        case ( mine, game.stage, turn.clock ) of
            ( True, Game.Guessing _, Running _ ) ->
                List.head game.bowl |> Maybe.andThen (wordView game)

            _ ->
                Nothing
    , canUndoGuess =
        case List.head room.history |> Maybe.map .stage of
            Just (Game.Guessing before) ->
                mine && before.id == turn.id

            _ ->
                False
    }


wordView : Game.Game -> WordId -> Maybe { id : WordId, text : String }
wordView game id =
    Dict.get id game.words |> Maybe.map (\word -> { id = id, text = word.text })


{-| Nothing has started yet, whichever game it will be.
-}
inLobby : RoomView -> Bool
inLobby room =
    room.game == Nothing && room.things == Nothing && room.deep == Nothing
