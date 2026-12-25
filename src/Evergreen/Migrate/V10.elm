module Evergreen.Migrate.V10 exposing (..)

{-| Deep Down joins Fishbowl and Things. Rooms carry on where they were, and
nobody has seen any of its words yet.

The old "switch game" button didn't say which game it meant, because there were
only two. A press that's still on its way when the app upgrades is dropped, so
nobody lands in the wrong game. They can press again.

-}

import Dict
import Evergreen.V10.Awards
import Evergreen.V10.Game
import Evergreen.V10.Hats
import Evergreen.V10.Rides
import Evergreen.V10.RoomView
import Evergreen.V10.TeamColor
import Evergreen.V10.Things
import Evergreen.V10.ThingsView
import Evergreen.V10.Types
import Evergreen.V9.Awards
import Evergreen.V9.Game
import Evergreen.V9.Hats
import Evergreen.V9.Rides
import Evergreen.V9.RoomView
import Evergreen.V9.TeamColor
import Evergreen.V9.Things
import Evergreen.V9.ThingsView
import Evergreen.V9.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe
import Set


frontendModel : Evergreen.V9.Types.FrontendModel -> ModelMigration Evergreen.V10.Types.FrontendModel Evergreen.V10.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V9.Types.BackendModel -> ModelMigration Evergreen.V10.Types.BackendModel Evergreen.V10.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V9.Types.FrontendMsg -> MsgMigration Evergreen.V10.Types.FrontendMsg Evergreen.V10.Types.FrontendMsg
frontendMsg old =
    case old of
        Evergreen.V9.Types.Asked Evergreen.V9.Game.SwitchGame ->
            MsgOldValueIgnored

        Evergreen.V9.Types.Did Evergreen.V9.Game.SwitchGame ->
            MsgOldValueIgnored

        _ ->
            MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V9.Types.ToBackend -> MsgMigration Evergreen.V10.Types.ToBackend Evergreen.V10.Types.BackendMsg
toBackend old =
    case old of
        Evergreen.V9.Types.Do _ Evergreen.V9.Game.SwitchGame ->
            MsgOldValueIgnored

        _ ->
            MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V9.Types.BackendMsg -> MsgMigration Evergreen.V10.Types.BackendMsg Evergreen.V10.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V9.Types.ToFrontend -> MsgMigration Evergreen.V10.Types.ToFrontend Evergreen.V10.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V9.Types.BackendModel -> Evergreen.V10.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V9.Types.FrontendModel -> Evergreen.V10.Types.FrontendModel
migrate_Types_FrontendModel old =
    { key = old.key
    , origin = old.origin
    , room = old.room |> migrate_Types_RoomStatus
    , now = old.now
    , serverAhead = old.serverAhead
    , nameDraft = old.nameDraft
    , creature = old.creature
    , codeDraft = old.codeDraft
    , adding = old.adding
    , watching = old.watching
    , drafts = old.drafts
    , answerDrafts = old.answerDrafts
    , promptDraft = old.promptDraft
    , openAnswer = old.openAnswer
    , hostOpen = old.hostOpen
    , hostTab = old.hostTab |> migrate_Types_HostTab
    , editing = old.editing
    , confirming =
        if old.confirming == Just Evergreen.V9.Game.SwitchGame then
            Nothing

        else
            old.confirming |> Maybe.map migrate_Game_Action
    , shared = old.shared
    , muted = old.muted
    , arrivals = old.arrivals
    , arrivalFrom = old.arrivalFrom
    , audience = old.audience
    , finaleFrom = old.finaleFrom
    , renaming = old.renaming
    , aiming = Nothing
    , way = Nothing
    , diveFrom = Nothing
    , keepStill = False
    }


migrate_Awards_Award : Evergreen.V9.Awards.Award -> Evergreen.V10.Awards.Award
migrate_Awards_Award old =
    { player = old.player
    , title = old.title |> migrate_Awards_Title
    , count = old.count
    , other = old.other
    , word = old.word
    }


migrate_Awards_Title : Evergreen.V9.Awards.Title -> Evergreen.V10.Awards.Title
migrate_Awards_Title old =
    case old of
        Evergreen.V9.Awards.EvilGenius ->
            Evergreen.V10.Awards.EvilGenius

        Evergreen.V9.Awards.SlowBurn ->
            Evergreen.V10.Awards.SlowBurn

        Evergreen.V9.Awards.BuzzerBeater ->
            Evergreen.V10.Awards.BuzzerBeater

        Evergreen.V9.Awards.PickyEater ->
            Evergreen.V10.Awards.PickyEater

        Evergreen.V9.Awards.OnARoll ->
            Evergreen.V10.Awards.OnARoll

        Evergreen.V9.Awards.TheCloser ->
            Evergreen.V10.Awards.TheCloser

        Evergreen.V9.Awards.QuickCatch ->
            Evergreen.V10.Awards.QuickCatch

        Evergreen.V9.Awards.FastestFins ->
            Evergreen.V10.Awards.FastestFins

        Evergreen.V9.Awards.MindReader ->
            Evergreen.V10.Awards.MindReader

        Evergreen.V9.Awards.SoftTouch ->
            Evergreen.V10.Awards.SoftTouch

        Evergreen.V9.Awards.LikeClockwork ->
            Evergreen.V10.Awards.LikeClockwork

        Evergreen.V9.Awards.CleanPlate ->
            Evergreen.V10.Awards.CleanPlate

        Evergreen.V9.Awards.MostlyHarmless ->
            Evergreen.V10.Awards.MostlyHarmless

        Evergreen.V9.Awards.SecretWeapon ->
            Evergreen.V10.Awards.SecretWeapon

        Evergreen.V9.Awards.PokerFace ->
            Evergreen.V10.Awards.PokerFace

        Evergreen.V9.Awards.Ghost ->
            Evergreen.V10.Awards.Ghost

        Evergreen.V9.Awards.KnowsTooMuch ->
            Evergreen.V10.Awards.KnowsTooMuch

        Evergreen.V9.Awards.OpenBook ->
            Evergreen.V10.Awards.OpenBook

        Evergreen.V9.Awards.HouseholdName ->
            Evergreen.V10.Awards.HouseholdName

        Evergreen.V9.Awards.QuickDraw ->
            Evergreen.V10.Awards.QuickDraw

        Evergreen.V9.Awards.WideNet ->
            Evergreen.V10.Awards.WideNet

        Evergreen.V9.Awards.Bloodhound ->
            Evergreen.V10.Awards.Bloodhound

        Evergreen.V9.Awards.FashionablyLate ->
            Evergreen.V10.Awards.FashionablyLate

        Evergreen.V9.Awards.HereComesTheJudge ->
            Evergreen.V10.Awards.HereComesTheJudge

        Evergreen.V9.Awards.HereForTheSnacks ->
            Evergreen.V10.Awards.HereForTheSnacks

        Evergreen.V9.Awards.ShowPony ->
            Evergreen.V10.Awards.ShowPony

        Evergreen.V9.Awards.NoDrama ->
            Evergreen.V10.Awards.NoDrama


migrate_Game_Action : Evergreen.V9.Game.Action -> Evergreen.V10.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V9.Game.ChooseMode p0 ->
            Evergreen.V10.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V9.Game.SwitchGame ->
            -- Dropped before it gets here: see `frontendMsg`, `toBackend` and `confirming`.
            Evergreen.V10.Game.SwitchTo Evergreen.V10.Game.Fishbowl

        Evergreen.V9.Game.InThings p0 ->
            Evergreen.V10.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V9.Game.Join p0 p1 ->
            Evergreen.V10.Game.Join p0 p1

        Evergreen.V9.Game.Rename p0 p1 ->
            Evergreen.V10.Game.Rename p0 p1

        Evergreen.V9.Game.SetEmblem p0 p1 ->
            Evergreen.V10.Game.SetEmblem p0 p1

        Evergreen.V9.Game.SetWord p0 p1 p2 ->
            Evergreen.V10.Game.SetWord p0 p1 p2

        Evergreen.V9.Game.Finalize p0 ->
            Evergreen.V10.Game.Finalize p0

        Evergreen.V9.Game.Unfinalize p0 ->
            Evergreen.V10.Game.Unfinalize p0

        Evergreen.V9.Game.RemovePlayer p0 ->
            Evergreen.V10.Game.RemovePlayer p0

        Evergreen.V9.Game.MovePlayer p0 p1 ->
            Evergreen.V10.Game.MovePlayer p0 p1

        Evergreen.V9.Game.ShuffleTeams ->
            Evergreen.V10.Game.ShuffleTeams

        Evergreen.V9.Game.SetTeamCount p0 ->
            Evergreen.V10.Game.SetTeamCount p0

        Evergreen.V9.Game.RenameTeam p0 p1 ->
            Evergreen.V10.Game.RenameTeam p0 p1

        Evergreen.V9.Game.LetTeamBehindStart p0 ->
            Evergreen.V10.Game.LetTeamBehindStart p0

        Evergreen.V9.Game.ShowOff p0 ->
            Evergreen.V10.Game.ShowOff p0

        Evergreen.V9.Game.StealHat p0 p1 ->
            Evergreen.V10.Game.StealHat p0 p1

        Evergreen.V9.Game.PickRide p0 p1 ->
            Evergreen.V10.Game.PickRide p0 (p1 |> migrate_Rides_Ride)

        Evergreen.V9.Game.PickColor p0 p1 ->
            Evergreen.V10.Game.PickColor p0 (p1 |> migrate_TeamColor_TeamColor)

        Evergreen.V9.Game.SetWordsPerPlayer p0 ->
            Evergreen.V10.Game.SetWordsPerPlayer p0

        Evergreen.V9.Game.StartGame ->
            Evergreen.V10.Game.StartGame

        Evergreen.V9.Game.ClaimClues ->
            Evergreen.V10.Game.ClaimClues

        Evergreen.V9.Game.PickClueGiver p0 ->
            Evergreen.V10.Game.PickClueGiver p0

        Evergreen.V9.Game.ReleaseClues ->
            Evergreen.V10.Game.ReleaseClues

        Evergreen.V9.Game.StartClock ->
            Evergreen.V10.Game.StartClock

        Evergreen.V9.Game.Guessed p0 ->
            Evergreen.V10.Game.Guessed p0

        Evergreen.V9.Game.Skip p0 ->
            Evergreen.V10.Game.Skip p0

        Evergreen.V9.Game.UndoGuess ->
            Evergreen.V10.Game.UndoGuess

        Evergreen.V9.Game.Pause ->
            Evergreen.V10.Game.Pause

        Evergreen.V9.Game.Resume ->
            Evergreen.V10.Game.Resume

        Evergreen.V9.Game.AdjustTime p0 ->
            Evergreen.V10.Game.AdjustTime p0

        Evergreen.V9.Game.EndTurn ->
            Evergreen.V10.Game.EndTurn

        Evergreen.V9.Game.ReopenTurn ->
            Evergreen.V10.Game.ReopenTurn

        Evergreen.V9.Game.CountInPlay ->
            Evergreen.V10.Game.CountInPlay

        Evergreen.V9.Game.TakeBack p0 ->
            Evergreen.V10.Game.TakeBack p0

        Evergreen.V9.Game.SetUpTeam p0 ->
            Evergreen.V10.Game.SetUpTeam p0

        Evergreen.V9.Game.AdjustScore p0 p1 ->
            Evergreen.V10.Game.AdjustScore p0 p1

        Evergreen.V9.Game.NextRound ->
            Evergreen.V10.Game.NextRound

        Evergreen.V9.Game.RestartRound ->
            Evergreen.V10.Game.RestartRound

        Evergreen.V9.Game.Undo ->
            Evergreen.V10.Game.Undo

        Evergreen.V9.Game.BackToLobby ->
            Evergreen.V10.Game.BackToLobby

        Evergreen.V9.Game.PlayAgain ->
            Evergreen.V10.Game.PlayAgain

        Evergreen.V9.Game.MakeHost p0 ->
            Evergreen.V10.Game.MakeHost p0

        Evergreen.V9.Game.BecomeHost ->
            Evergreen.V10.Game.BecomeHost


migrate_Game_Clock : Evergreen.V9.Game.Clock -> Evergreen.V10.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V9.Game.Running p0 ->
            Evergreen.V10.Game.Running p0

        Evergreen.V9.Game.Paused p0 ->
            Evergreen.V10.Game.Paused p0


migrate_Game_Game : Evergreen.V9.Game.Game -> Evergreen.V10.Game.Game
migrate_Game_Game old =
    { round = old.round
    , words = old.words
    , bowl = old.bowl
    , solved = old.solved
    , adjustments = old.adjustments
    , upTeam = old.upTeam
    , upNext = old.upNext
    , nextTurnMs = old.nextTurnMs
    , turnCount = old.turnCount
    , lastTurn = old.lastTurn |> Maybe.map migrate_Game_LastTurn
    , stage = old.stage |> migrate_Game_Stage
    , wordTimes = old.wordTimes
    , wordSince = old.wordSince
    , turnFrom = old.turnFrom
    , skips = old.skips
    }


migrate_Game_Job : Evergreen.V9.Game.Job -> Evergreen.V10.Game.Job
migrate_Game_Job old =
    case old of
        Evergreen.V9.Game.PicksRide ->
            Evergreen.V10.Game.PicksRide

        Evergreen.V9.Game.PicksColor ->
            Evergreen.V10.Game.PicksColor

        Evergreen.V9.Game.PicksName ->
            Evergreen.V10.Game.PicksName


migrate_Game_LastTurn : Evergreen.V9.Game.LastTurn -> Evergreen.V10.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V9.Game.Mode -> Evergreen.V10.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V9.Game.Fishbowl ->
            Evergreen.V10.Game.Fishbowl

        Evergreen.V9.Game.Things ->
            Evergreen.V10.Game.Things


migrate_Game_Phase : Evergreen.V9.Game.Phase -> Evergreen.V10.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V9.Game.Lobby ->
            Evergreen.V10.Game.Lobby

        Evergreen.V9.Game.Playing p0 ->
            Evergreen.V10.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V9.Game.PlayingThings p0 ->
            Evergreen.V10.Game.PlayingThings (p0 |> migrate_Things_Game)


migrate_Game_Player : Evergreen.V9.Game.Player -> Evergreen.V10.Game.Player
migrate_Game_Player old =
    { name = old.name
    , emblem = old.emblem
    , team = old.team
    , session = old.session
    , words = old.words
    , finalized = old.finalized
    , finishedAt = old.finishedAt
    , cluesGiven = old.cluesGiven
    , wins = old.wins
    , shows = old.shows
    , showedAt = old.showedAt
    , title = old.title |> Maybe.map migrate_Awards_Title
    , hat = old.hat |> Maybe.map migrate_Hats_Hat
    , hatAt = old.hatAt
    , hatMoves = old.hatMoves
    , stoleAt = old.stoleAt
    , robbed =
        old.robbed
            |> Maybe.map
                (\rec ->
                    { by = rec.by
                    , hat = rec.hat |> migrate_Hats_Hat
                    }
                )
    }


migrate_Game_Room : Evergreen.V9.Game.Room -> Evergreen.V10.Game.Room
migrate_Game_Room old =
    { code = old.code
    , createdAt = old.createdAt
    , mode = old.mode |> migrate_Game_Mode
    , hosts = old.hosts
    , wordsPerPlayer = old.wordsPerPlayer
    , wordSet = old.wordSet
    , teamNames = old.teamNames
    , teamBehindStarts = old.teamBehindStarts
    , players = old.players |> Dict.map (\_ -> migrate_Game_Player)
    , nextPlayerId = old.nextPlayerId
    , phase = old.phase |> migrate_Game_Phase
    , history = old.history |> List.map migrate_Game_Game
    , seed = old.seed
    , promptsSeen = old.promptsSeen
    , pairsSeen = Set.empty
    , firstTo = 10
    , theft = old.theft |> Maybe.map migrate_Game_Theft
    , thefts = old.thefts
    , rides = old.rides |> Dict.map (\_ -> migrate_Rides_Ride)
    , colors = old.colors |> List.map migrate_TeamColor_TeamColor
    }


migrate_Game_Stage : Evergreen.V9.Game.Stage -> Evergreen.V10.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V9.Game.Between ->
            Evergreen.V10.Game.Between

        Evergreen.V9.Game.Ready p0 ->
            Evergreen.V10.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V9.Game.Guessing p0 ->
            Evergreen.V10.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V9.Game.RoundBreak p0 ->
            Evergreen.V10.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V9.Game.Over ->
            Evergreen.V10.Game.Over


migrate_Game_Theft : Evergreen.V9.Game.Theft -> Evergreen.V10.Game.Theft
migrate_Game_Theft old =
    { thief = old.thief
    , victim = old.victim
    , hat = old.hat |> migrate_Hats_Hat
    }


migrate_Game_Turn : Evergreen.V9.Game.Turn -> Evergreen.V10.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_Hats_Hat : Evergreen.V9.Hats.Hat -> Evergreen.V10.Hats.Hat
migrate_Hats_Hat old =
    case old of
        Evergreen.V9.Hats.Bowler ->
            Evergreen.V10.Hats.Bowler

        Evergreen.V9.Hats.Beret ->
            Evergreen.V10.Hats.Beret

        Evergreen.V9.Hats.Stetson ->
            Evergreen.V10.Hats.Stetson

        Evergreen.V9.Hats.FlatCap ->
            Evergreen.V10.Hats.FlatCap

        Evergreen.V9.Hats.Beanie ->
            Evergreen.V10.Hats.Beanie

        Evergreen.V9.Hats.CaptainsCap ->
            Evergreen.V10.Hats.CaptainsCap

        Evergreen.V9.Hats.SantaHat ->
            Evergreen.V10.Hats.SantaHat


migrate_Rides_Ride : Evergreen.V9.Rides.Ride -> Evergreen.V10.Rides.Ride
migrate_Rides_Ride old =
    case old of
        Evergreen.V9.Rides.PirateShip ->
            Evergreen.V10.Rides.PirateShip

        Evergreen.V9.Rides.Submarine ->
            Evergreen.V10.Rides.Submarine

        Evergreen.V9.Rides.Canoe ->
            Evergreen.V10.Rides.Canoe

        Evergreen.V9.Rides.Bathtub ->
            Evergreen.V10.Rides.Bathtub

        Evergreen.V9.Rides.Couch ->
            Evergreen.V10.Rides.Couch


migrate_RoomView_Boat : Evergreen.V9.RoomView.Boat -> Evergreen.V10.RoomView.Boat
migrate_RoomView_Boat old =
    { team = old.team
    , color = old.color |> migrate_TeamColor_TeamColor
    , ride = old.ride |> Maybe.map migrate_Rides_Ride
    , captain = old.captain
    , painter = old.painter
    , namer = old.namer
    , upForGrabs = old.upForGrabs |> List.map migrate_Game_Job
    }


migrate_RoomView_GameView : Evergreen.V9.RoomView.GameView -> Evergreen.V10.RoomView.GameView
migrate_RoomView_GameView old =
    { round = old.round
    , wordsLeft = old.wordsLeft
    , wordsTotal = old.wordsTotal
    , scores = old.scores
    , upTeam = old.upTeam
    , suggested = old.suggested
    , nextTurnMs = old.nextTurnMs
    , last = old.last |> Maybe.map migrate_RoomView_LastTurnView
    , history = old.history
    , moment = old.moment |> migrate_RoomView_Moment
    }


migrate_RoomView_LastTurnView : Evergreen.V9.RoomView.LastTurnView -> Evergreen.V10.RoomView.LastTurnView
migrate_RoomView_LastTurnView old =
    { team = old.team
    , player = old.player
    , guessed = old.guessed
    , canFix = old.canFix
    , wordInPlay = old.wordInPlay
    , sameRound = old.sameRound
    , remark = old.remark |> Maybe.map migrate_Awards_Award
    }


migrate_RoomView_Mine : Evergreen.V9.RoomView.Mine -> Evergreen.V10.RoomView.Mine
migrate_RoomView_Mine old =
    { id = old.id
    , name = old.name
    , emblem = old.emblem
    , hat = old.hat |> Maybe.map migrate_Hats_Hat
    , words = old.words
    , finalized = old.finalized
    , stoleAt = old.stoleAt
    , robbed =
        old.robbed
            |> Maybe.map
                (\rec ->
                    { by = rec.by
                    , hat = rec.hat |> migrate_Hats_Hat
                    }
                )
    , mayShowOff = old.mayShowOff
    }


migrate_RoomView_Moment : Evergreen.V9.RoomView.Moment -> Evergreen.V10.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V9.RoomView.BetweenTurns ->
            Evergreen.V10.RoomView.BetweenTurns

        Evergreen.V9.RoomView.GettingReady p0 ->
            Evergreen.V10.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V9.RoomView.Guessing p0 ->
            Evergreen.V10.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V9.RoomView.BetweenRounds p0 ->
            Evergreen.V10.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V9.RoomView.GameOver ->
            Evergreen.V10.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V9.RoomView.Person -> Evergreen.V10.RoomView.Person
migrate_RoomView_Person old =
    { id = old.id
    , name = old.name
    , emblem = old.emblem
    , hat = old.hat |> Maybe.map migrate_Hats_Hat
    , hatIsNews = old.hatIsNews
    , hatMoves = old.hatMoves
    , team = old.team
    , finalized = old.finalized
    , here = old.here
    , isHost = old.isHost
    , wins = old.wins
    , shows = old.shows
    , title = old.title |> Maybe.map migrate_Awards_Title
    }


migrate_RoomView_RoomView : Evergreen.V9.RoomView.RoomView -> Evergreen.V10.RoomView.RoomView
migrate_RoomView_RoomView old =
    { code = old.code
    , mode = old.mode |> migrate_Game_Mode
    , serverNow = old.serverNow
    , isHost = old.isHost
    , hostHere = old.hostHere
    , wordsPerPlayer = old.wordsPerPlayer
    , wordSet = old.wordSet
    , teamNames = old.teamNames
    , teamBehindStarts = old.teamBehindStarts
    , wonBefore = old.wonBefore
    , mine = old.mine |> List.map migrate_RoomView_Mine
    , people = old.people |> List.map migrate_RoomView_Person
    , canUndo = old.canUndo
    , theft = old.theft |> Maybe.map migrate_Game_Theft
    , thefts = old.thefts
    , fleet = old.fleet |> List.map migrate_RoomView_Boat
    , awards = old.awards |> List.map migrate_Awards_Award
    , game = old.game |> Maybe.map migrate_RoomView_GameView
    , things = old.things |> Maybe.map migrate_ThingsView_ThingsView
    , deep = Nothing
    , firstTo = 10
    }


migrate_RoomView_TurnView : Evergreen.V9.RoomView.TurnView -> Evergreen.V10.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_TeamColor_TeamColor : Evergreen.V9.TeamColor.TeamColor -> Evergreen.V10.TeamColor.TeamColor
migrate_TeamColor_TeamColor old =
    case old of
        Evergreen.V9.TeamColor.Coral ->
            Evergreen.V10.TeamColor.Coral

        Evergreen.V9.TeamColor.Lagoon ->
            Evergreen.V10.TeamColor.Lagoon

        Evergreen.V9.TeamColor.Kelp ->
            Evergreen.V10.TeamColor.Kelp

        Evergreen.V9.TeamColor.Moonlight ->
            Evergreen.V10.TeamColor.Moonlight

        Evergreen.V9.TeamColor.Flamingo ->
            Evergreen.V10.TeamColor.Flamingo

        Evergreen.V9.TeamColor.Tangerine ->
            Evergreen.V10.TeamColor.Tangerine


migrate_ThingsView_Moment : Evergreen.V9.ThingsView.Moment -> Evergreen.V10.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V9.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V10.ThingsView.ChoosingPrompt p0

        Evergreen.V9.ThingsView.WritingAnswers p0 ->
            Evergreen.V10.ThingsView.WritingAnswers p0

        Evergreen.V9.ThingsView.ReadingAnswers p0 ->
            Evergreen.V10.ThingsView.ReadingAnswers p0

        Evergreen.V9.ThingsView.GameOver ->
            Evergreen.V10.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V9.ThingsView.ThingsView -> Evergreen.V10.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V9.Things.Action -> Evergreen.V10.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V9.Things.ClaimJudge ->
            Evergreen.V10.Things.ClaimJudge

        Evergreen.V9.Things.ReleaseJudge ->
            Evergreen.V10.Things.ReleaseJudge

        Evergreen.V9.Things.SetJudge p0 ->
            Evergreen.V10.Things.SetJudge p0

        Evergreen.V9.Things.PickPrompt p0 ->
            Evergreen.V10.Things.PickPrompt p0

        Evergreen.V9.Things.OtherPrompts ->
            Evergreen.V10.Things.OtherPrompts

        Evergreen.V9.Things.ChangePrompt ->
            Evergreen.V10.Things.ChangePrompt

        Evergreen.V9.Things.WriteAnswer p0 p1 ->
            Evergreen.V10.Things.WriteAnswer p0 p1

        Evergreen.V9.Things.EditAnswer p0 ->
            Evergreen.V10.Things.EditAnswer p0

        Evergreen.V9.Things.StartReading ->
            Evergreen.V10.Things.StartReading

        Evergreen.V9.Things.Award p0 p1 ->
            Evergreen.V10.Things.Award p0 p1

        Evergreen.V9.Things.NextPrompt ->
            Evergreen.V10.Things.NextPrompt

        Evergreen.V9.Things.AdjustPoints p0 p1 ->
            Evergreen.V10.Things.AdjustPoints p0 p1

        Evergreen.V9.Things.Finish ->
            Evergreen.V10.Things.Finish


migrate_Things_Game : Evergreen.V9.Things.Game -> Evergreen.V10.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Stage : Evergreen.V9.Things.Stage -> Evergreen.V10.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V9.Things.Choosing p0 ->
            Evergreen.V10.Things.Choosing p0

        Evergreen.V9.Things.Writing p0 ->
            Evergreen.V10.Things.Writing p0

        Evergreen.V9.Things.Reading p0 ->
            Evergreen.V10.Things.Reading p0

        Evergreen.V9.Things.Over ->
            Evergreen.V10.Things.Over


migrate_Things_State : Evergreen.V9.Things.State -> Evergreen.V10.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = old.log
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_BackendMsg : Evergreen.V9.Types.BackendMsg -> Evergreen.V10.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V9.Types.Connected p0 p1 ->
            Evergreen.V10.Types.Connected p0 p1

        Evergreen.V9.Types.Disconnected p0 p1 ->
            Evergreen.V10.Types.Disconnected p0 p1

        Evergreen.V9.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V10.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V9.Types.CheckedClocks p0 ->
            Evergreen.V10.Types.CheckedClocks p0


migrate_Types_FrontendMsg : Evergreen.V9.Types.FrontendMsg -> Evergreen.V10.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V9.Types.UrlClicked p0 ->
            Evergreen.V10.Types.UrlClicked p0

        Evergreen.V9.Types.UrlChanged p0 ->
            Evergreen.V10.Types.UrlChanged p0

        Evergreen.V9.Types.Started p0 ->
            Evergreen.V10.Types.Started p0

        Evergreen.V9.Types.Ticked p0 ->
            Evergreen.V10.Types.Ticked p0

        Evergreen.V9.Types.Received p0 p1 ->
            Evergreen.V10.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V9.Types.PressedCreateRoom ->
            Evergreen.V10.Types.PressedCreateRoom

        Evergreen.V9.Types.TypedCode p0 ->
            Evergreen.V10.Types.TypedCode p0

        Evergreen.V9.Types.PressedOpenCode ->
            Evergreen.V10.Types.PressedOpenCode

        Evergreen.V9.Types.TypedName p0 ->
            Evergreen.V10.Types.TypedName p0

        Evergreen.V9.Types.PickedCreature p0 ->
            Evergreen.V10.Types.PickedCreature p0

        Evergreen.V9.Types.ShowedOff p0 ->
            Evergreen.V10.Types.ShowedOff p0

        Evergreen.V9.Types.PressedJoin ->
            Evergreen.V10.Types.PressedJoin

        Evergreen.V9.Types.PressedWatch ->
            Evergreen.V10.Types.PressedWatch

        Evergreen.V9.Types.PressedAddPerson ->
            Evergreen.V10.Types.PressedAddPerson

        Evergreen.V9.Types.PressedCancelAdd ->
            Evergreen.V10.Types.PressedCancelAdd

        Evergreen.V9.Types.TypedWord p0 p1 p2 ->
            Evergreen.V10.Types.TypedWord p0 p1 p2

        Evergreen.V9.Types.TypedPrompt p0 ->
            Evergreen.V10.Types.TypedPrompt p0

        Evergreen.V9.Types.TypedAnswer p0 p1 ->
            Evergreen.V10.Types.TypedAnswer p0 p1

        Evergreen.V9.Types.PressedAnswer p0 ->
            Evergreen.V10.Types.PressedAnswer p0

        Evergreen.V9.Types.PressedAnswerCard p0 ->
            Evergreen.V10.Types.PressedAnswerCard p0

        Evergreen.V9.Types.PressedShare p0 ->
            Evergreen.V10.Types.PressedShare p0

        Evergreen.V9.Types.PressedMute ->
            Evergreen.V10.Types.PressedMute

        Evergreen.V9.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V10.Types.PressedRenameTeam p0 p1

        Evergreen.V9.Types.TypedTeamName p0 ->
            Evergreen.V10.Types.TypedTeamName p0

        Evergreen.V9.Types.PressedSaveTeamName ->
            Evergreen.V10.Types.PressedSaveTeamName

        Evergreen.V9.Types.PressedHost ->
            Evergreen.V10.Types.PressedHost

        Evergreen.V9.Types.PickedHostTab p0 ->
            Evergreen.V10.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V9.Types.PressedPerson p0 ->
            Evergreen.V10.Types.PressedPerson p0

        Evergreen.V9.Types.Asked p0 ->
            Evergreen.V10.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V9.Types.Did p0 ->
            Evergreen.V10.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V9.Types.ChangedMind ->
            Evergreen.V10.Types.ChangedMind

        Evergreen.V9.Types.PressedSkipTitles ->
            Evergreen.V10.Types.PressedSkipTitles


migrate_Types_HostTab : Evergreen.V9.Types.HostTab -> Evergreen.V10.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V9.Types.NowTab ->
            Evergreen.V10.Types.NowTab

        Evergreen.V9.Types.PeopleTab ->
            Evergreen.V10.Types.PeopleTab

        Evergreen.V9.Types.GameTab ->
            Evergreen.V10.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V9.Types.RoomStatus -> Evergreen.V10.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V9.Types.NoRoom ->
            Evergreen.V10.Types.NoRoom

        Evergreen.V9.Types.Opening p0 ->
            Evergreen.V10.Types.Opening p0

        Evergreen.V9.Types.Missing p0 ->
            Evergreen.V10.Types.Missing p0

        Evergreen.V9.Types.InRoom p0 ->
            Evergreen.V10.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V9.Types.MeetingRegulars p0 ->
            Evergreen.V10.Types.MeetingRegulars p0


migrate_Types_ToBackend : Evergreen.V9.Types.ToBackend -> Evergreen.V10.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V9.Types.CreateRoom ->
            Evergreen.V10.Types.CreateRoom

        Evergreen.V9.Types.OpenRoom p0 ->
            Evergreen.V10.Types.OpenRoom p0

        Evergreen.V9.Types.Do p0 p1 ->
            Evergreen.V10.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_ToFrontend : Evergreen.V9.Types.ToFrontend -> Evergreen.V10.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V9.Types.Hello ->
            Evergreen.V10.Types.Hello

        Evergreen.V9.Types.RoomIs p0 ->
            Evergreen.V10.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V9.Types.NoSuchRoom p0 ->
            Evergreen.V10.Types.NoSuchRoom p0
