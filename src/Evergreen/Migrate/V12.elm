module Evergreen.Migrate.V12 exposing (..)

{-| Teams can dare whoever gives clues in Fishbowl, and the shared screen tells
the score after each turn. Rooms carry on where they were. A game that's already
going has no dares until its next turn ends.
-}

import Dict
import Evergreen.V10.Awards
import Evergreen.V10.Deep
import Evergreen.V10.DeepView
import Evergreen.V10.Depths
import Evergreen.V10.Game
import Evergreen.V10.Hats
import Evergreen.V10.Rides
import Evergreen.V10.RoomView
import Evergreen.V10.TeamColor
import Evergreen.V10.Things
import Evergreen.V10.ThingsView
import Evergreen.V10.Types
import Evergreen.V12.Awards
import Evergreen.V12.Deep
import Evergreen.V12.DeepView
import Evergreen.V12.Depths
import Evergreen.V12.Game
import Evergreen.V12.Hats
import Evergreen.V12.Rides
import Evergreen.V12.RoomView
import Evergreen.V12.TeamColor
import Evergreen.V12.Things
import Evergreen.V12.ThingsView
import Evergreen.V12.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe


frontendModel : Evergreen.V10.Types.FrontendModel -> ModelMigration Evergreen.V12.Types.FrontendModel Evergreen.V12.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V10.Types.BackendModel -> ModelMigration Evergreen.V12.Types.BackendModel Evergreen.V12.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V10.Types.FrontendMsg -> MsgMigration Evergreen.V12.Types.FrontendMsg Evergreen.V12.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V10.Types.ToBackend -> MsgMigration Evergreen.V12.Types.ToBackend Evergreen.V12.Types.BackendMsg
toBackend old =
    MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V10.Types.BackendMsg -> MsgMigration Evergreen.V12.Types.BackendMsg Evergreen.V12.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V10.Types.ToFrontend -> MsgMigration Evergreen.V12.Types.ToFrontend Evergreen.V12.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V10.Types.BackendModel -> Evergreen.V12.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V10.Types.FrontendModel -> Evergreen.V12.Types.FrontendModel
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
    , confirming = old.confirming |> Maybe.map migrate_Game_Action
    , shared = old.shared
    , muted = old.muted
    , arrivals = old.arrivals
    , arrivalFrom = old.arrivalFrom
    , audience = old.audience
    , finaleFrom = old.finaleFrom
    , recap = Nothing
    , renaming = old.renaming
    , aiming = old.aiming
    , way = old.way
    , diveFrom = old.diveFrom
    , keepStill = old.keepStill
    }


migrate_Awards_Award : Evergreen.V10.Awards.Award -> Evergreen.V12.Awards.Award
migrate_Awards_Award old =
    { player = old.player
    , title = old.title |> migrate_Awards_Title
    , count = old.count
    , other = old.other
    , word = old.word
    }


migrate_Awards_Title : Evergreen.V10.Awards.Title -> Evergreen.V12.Awards.Title
migrate_Awards_Title old =
    case old of
        Evergreen.V10.Awards.EvilGenius ->
            Evergreen.V12.Awards.EvilGenius

        Evergreen.V10.Awards.SlowBurn ->
            Evergreen.V12.Awards.SlowBurn

        Evergreen.V10.Awards.BuzzerBeater ->
            Evergreen.V12.Awards.BuzzerBeater

        Evergreen.V10.Awards.PickyEater ->
            Evergreen.V12.Awards.PickyEater

        Evergreen.V10.Awards.OnARoll ->
            Evergreen.V12.Awards.OnARoll

        Evergreen.V10.Awards.TheCloser ->
            Evergreen.V12.Awards.TheCloser

        Evergreen.V10.Awards.QuickCatch ->
            Evergreen.V12.Awards.QuickCatch

        Evergreen.V10.Awards.FastestFins ->
            Evergreen.V12.Awards.FastestFins

        Evergreen.V10.Awards.MindReader ->
            Evergreen.V12.Awards.MindReader

        Evergreen.V10.Awards.SoftTouch ->
            Evergreen.V12.Awards.SoftTouch

        Evergreen.V10.Awards.LikeClockwork ->
            Evergreen.V12.Awards.LikeClockwork

        Evergreen.V10.Awards.CleanPlate ->
            Evergreen.V12.Awards.CleanPlate

        Evergreen.V10.Awards.MostlyHarmless ->
            Evergreen.V12.Awards.MostlyHarmless

        Evergreen.V10.Awards.SecretWeapon ->
            Evergreen.V12.Awards.SecretWeapon

        Evergreen.V10.Awards.PokerFace ->
            Evergreen.V12.Awards.PokerFace

        Evergreen.V10.Awards.Ghost ->
            Evergreen.V12.Awards.Ghost

        Evergreen.V10.Awards.KnowsTooMuch ->
            Evergreen.V12.Awards.KnowsTooMuch

        Evergreen.V10.Awards.OpenBook ->
            Evergreen.V12.Awards.OpenBook

        Evergreen.V10.Awards.HouseholdName ->
            Evergreen.V12.Awards.HouseholdName

        Evergreen.V10.Awards.QuickDraw ->
            Evergreen.V12.Awards.QuickDraw

        Evergreen.V10.Awards.WideNet ->
            Evergreen.V12.Awards.WideNet

        Evergreen.V10.Awards.Bloodhound ->
            Evergreen.V12.Awards.Bloodhound

        Evergreen.V10.Awards.FashionablyLate ->
            Evergreen.V12.Awards.FashionablyLate

        Evergreen.V10.Awards.HereComesTheJudge ->
            Evergreen.V12.Awards.HereComesTheJudge

        Evergreen.V10.Awards.HereForTheSnacks ->
            Evergreen.V12.Awards.HereForTheSnacks

        Evergreen.V10.Awards.Lighthouse ->
            Evergreen.V12.Awards.Lighthouse

        Evergreen.V10.Awards.SpotOn ->
            Evergreen.V12.Awards.SpotOn

        Evergreen.V10.Awards.HomingPigeon ->
            Evergreen.V12.Awards.HomingPigeon

        Evergreen.V10.Awards.TreasureMap ->
            Evergreen.V12.Awards.TreasureMap

        Evergreen.V10.Awards.Cannonball ->
            Evergreen.V12.Awards.Cannonball

        Evergreen.V10.Awards.DeepThinker ->
            Evergreen.V12.Awards.DeepThinker

        Evergreen.V10.Awards.DeepEnd ->
            Evergreen.V12.Awards.DeepEnd

        Evergreen.V10.Awards.ShallowEnd ->
            Evergreen.V12.Awards.ShallowEnd

        Evergreen.V10.Awards.ColdFeet ->
            Evergreen.V12.Awards.ColdFeet

        Evergreen.V10.Awards.ShowPony ->
            Evergreen.V12.Awards.ShowPony

        Evergreen.V10.Awards.NoDrama ->
            Evergreen.V12.Awards.NoDrama


migrate_DeepView_DeepView : Evergreen.V10.DeepView.DeepView -> Evergreen.V12.DeepView.DeepView
migrate_DeepView_DeepView old =
    { clue = old.clue
    , firstTo = old.firstTo
    , hider = old.hider
    , team = old.team
    , light = old.light
    , claimed = old.claimed
    , secret = old.secret
    , pair = old.pair
    , diver = old.diver
    , bearer = old.bearer
    , mayDive = old.mayDive
    , mayPoint = old.mayPoint
    , scores = old.scores
    , last = old.last
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_DeepView_Moment
    }


migrate_DeepView_Moment : Evergreen.V10.DeepView.Moment -> Evergreen.V12.DeepView.Moment
migrate_DeepView_Moment old =
    case old of
        Evergreen.V10.DeepView.NextUp ->
            Evergreen.V12.DeepView.NextUp

        Evergreen.V10.DeepView.Choosing p0 ->
            Evergreen.V12.DeepView.Choosing p0

        Evergreen.V10.DeepView.Lighting p0 ->
            Evergreen.V12.DeepView.Lighting p0

        Evergreen.V10.DeepView.Revealed ->
            Evergreen.V12.DeepView.Revealed

        Evergreen.V10.DeepView.GameOver ->
            Evergreen.V12.DeepView.GameOver


migrate_Deep_Action : Evergreen.V10.Deep.Action -> Evergreen.V12.Deep.Action
migrate_Deep_Action old =
    case old of
        Evergreen.V10.Deep.ClaimHiding ->
            Evergreen.V12.Deep.ClaimHiding

        Evergreen.V10.Deep.ReleaseHiding ->
            Evergreen.V12.Deep.ReleaseHiding

        Evergreen.V10.Deep.PickHider p0 ->
            Evergreen.V12.Deep.PickHider p0

        Evergreen.V10.Deep.SetHider p0 ->
            Evergreen.V12.Deep.SetHider p0

        Evergreen.V10.Deep.OtherWords ->
            Evergreen.V12.Deep.OtherWords

        Evergreen.V10.Deep.SaidIt ->
            Evergreen.V12.Deep.SaidIt

        Evergreen.V10.Deep.PutAway ->
            Evergreen.V12.Deep.PutAway

        Evergreen.V10.Deep.Aim p0 ->
            Evergreen.V12.Deep.Aim p0

        Evergreen.V10.Deep.Dive p0 ->
            Evergreen.V12.Deep.Dive p0

        Evergreen.V10.Deep.Shine p0 ->
            Evergreen.V12.Deep.Shine p0

        Evergreen.V10.Deep.NextClue ->
            Evergreen.V12.Deep.NextClue

        Evergreen.V10.Deep.SkipClue ->
            Evergreen.V12.Deep.SkipClue

        Evergreen.V10.Deep.DiveAgain ->
            Evergreen.V12.Deep.DiveAgain

        Evergreen.V10.Deep.AdjustPoints p0 p1 ->
            Evergreen.V12.Deep.AdjustPoints p0 p1

        Evergreen.V10.Deep.Finish ->
            Evergreen.V12.Deep.Finish


migrate_Deep_Game : Evergreen.V10.Deep.Game -> Evergreen.V12.Deep.Game
migrate_Deep_Game old =
    { state = old.state |> migrate_Deep_State
    , history = old.history |> List.map migrate_Deep_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Deep_Stage : Evergreen.V10.Deep.Stage -> Evergreen.V12.Deep.Stage
migrate_Deep_Stage old =
    case old of
        Evergreen.V10.Deep.Hiding ->
            Evergreen.V12.Deep.Hiding

        Evergreen.V10.Deep.Diving p0 ->
            Evergreen.V12.Deep.Diving p0

        Evergreen.V10.Deep.Pointing p0 ->
            Evergreen.V12.Deep.Pointing p0

        Evergreen.V10.Deep.Found ->
            Evergreen.V12.Deep.Found

        Evergreen.V10.Deep.Over ->
            Evergreen.V12.Deep.Over


migrate_Deep_State : Evergreen.V10.Deep.State -> Evergreen.V12.Deep.State
migrate_Deep_State old =
    { clue = old.clue
    , hider = old.hider
    , team = old.team
    , light = old.light
    , hiderSession = old.hiderSession
    , hid = old.hid
    , pair = old.pair |> migrate_Depths_Pair
    , at = old.at
    , adjustments = old.adjustments
    , log = old.log
    , grabs = old.grabs
    , stage = old.stage |> migrate_Deep_Stage
    }


migrate_Depths_Pair : Evergreen.V10.Depths.Pair -> Evergreen.V12.Depths.Pair
migrate_Depths_Pair old =
    old


migrate_Game_Action : Evergreen.V10.Game.Action -> Evergreen.V12.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V10.Game.ChooseMode p0 ->
            Evergreen.V12.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V10.Game.SwitchTo p0 ->
            Evergreen.V12.Game.SwitchTo (p0 |> migrate_Game_Mode)

        Evergreen.V10.Game.InThings p0 ->
            Evergreen.V12.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V10.Game.InDeep p0 ->
            Evergreen.V12.Game.InDeep (p0 |> migrate_Deep_Action)

        Evergreen.V10.Game.SetFirstTo p0 ->
            Evergreen.V12.Game.SetFirstTo p0

        Evergreen.V10.Game.Join p0 p1 ->
            Evergreen.V12.Game.Join p0 p1

        Evergreen.V10.Game.Rename p0 p1 ->
            Evergreen.V12.Game.Rename p0 p1

        Evergreen.V10.Game.SetEmblem p0 p1 ->
            Evergreen.V12.Game.SetEmblem p0 p1

        Evergreen.V10.Game.SetWord p0 p1 p2 ->
            Evergreen.V12.Game.SetWord p0 p1 p2

        Evergreen.V10.Game.Finalize p0 ->
            Evergreen.V12.Game.Finalize p0

        Evergreen.V10.Game.Unfinalize p0 ->
            Evergreen.V12.Game.Unfinalize p0

        Evergreen.V10.Game.RemovePlayer p0 ->
            Evergreen.V12.Game.RemovePlayer p0

        Evergreen.V10.Game.MovePlayer p0 p1 ->
            Evergreen.V12.Game.MovePlayer p0 p1

        Evergreen.V10.Game.ShuffleTeams ->
            Evergreen.V12.Game.ShuffleTeams

        Evergreen.V10.Game.SetTeamCount p0 ->
            Evergreen.V12.Game.SetTeamCount p0

        Evergreen.V10.Game.RenameTeam p0 p1 ->
            Evergreen.V12.Game.RenameTeam p0 p1

        Evergreen.V10.Game.LetTeamBehindStart p0 ->
            Evergreen.V12.Game.LetTeamBehindStart p0

        Evergreen.V10.Game.ShowOff p0 ->
            Evergreen.V12.Game.ShowOff p0

        Evergreen.V10.Game.StealHat p0 p1 ->
            Evergreen.V12.Game.StealHat p0 p1

        Evergreen.V10.Game.PickRide p0 p1 ->
            Evergreen.V12.Game.PickRide p0 (p1 |> migrate_Rides_Ride)

        Evergreen.V10.Game.PickColor p0 p1 ->
            Evergreen.V12.Game.PickColor p0 (p1 |> migrate_TeamColor_TeamColor)

        Evergreen.V10.Game.SetWordsPerPlayer p0 ->
            Evergreen.V12.Game.SetWordsPerPlayer p0

        Evergreen.V10.Game.StartGame ->
            Evergreen.V12.Game.StartGame

        Evergreen.V10.Game.ClaimClues ->
            Evergreen.V12.Game.ClaimClues

        Evergreen.V10.Game.PickClueGiver p0 ->
            Evergreen.V12.Game.PickClueGiver p0

        Evergreen.V10.Game.ReleaseClues ->
            Evergreen.V12.Game.ReleaseClues

        Evergreen.V10.Game.StartClock ->
            Evergreen.V12.Game.StartClock

        Evergreen.V10.Game.Guessed p0 ->
            Evergreen.V12.Game.Guessed p0

        Evergreen.V10.Game.Skip p0 ->
            Evergreen.V12.Game.Skip p0

        Evergreen.V10.Game.UndoGuess ->
            Evergreen.V12.Game.UndoGuess

        Evergreen.V10.Game.Pause ->
            Evergreen.V12.Game.Pause

        Evergreen.V10.Game.Resume ->
            Evergreen.V12.Game.Resume

        Evergreen.V10.Game.AdjustTime p0 ->
            Evergreen.V12.Game.AdjustTime p0

        Evergreen.V10.Game.EndTurn ->
            Evergreen.V12.Game.EndTurn

        Evergreen.V10.Game.ReopenTurn ->
            Evergreen.V12.Game.ReopenTurn

        Evergreen.V10.Game.CountInPlay ->
            Evergreen.V12.Game.CountInPlay

        Evergreen.V10.Game.TakeBack p0 ->
            Evergreen.V12.Game.TakeBack p0

        Evergreen.V10.Game.SetUpTeam p0 ->
            Evergreen.V12.Game.SetUpTeam p0

        Evergreen.V10.Game.AdjustScore p0 p1 ->
            Evergreen.V12.Game.AdjustScore p0 p1

        Evergreen.V10.Game.NextRound ->
            Evergreen.V12.Game.NextRound

        Evergreen.V10.Game.RestartRound ->
            Evergreen.V12.Game.RestartRound

        Evergreen.V10.Game.Undo ->
            Evergreen.V12.Game.Undo

        Evergreen.V10.Game.BackToLobby ->
            Evergreen.V12.Game.BackToLobby

        Evergreen.V10.Game.PlayAgain ->
            Evergreen.V12.Game.PlayAgain

        Evergreen.V10.Game.MakeHost p0 ->
            Evergreen.V12.Game.MakeHost p0

        Evergreen.V10.Game.BecomeHost ->
            Evergreen.V12.Game.BecomeHost


migrate_Game_Clock : Evergreen.V10.Game.Clock -> Evergreen.V12.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V10.Game.Running p0 ->
            Evergreen.V12.Game.Running p0

        Evergreen.V10.Game.Paused p0 ->
            Evergreen.V12.Game.Paused p0


migrate_Game_Game : Evergreen.V10.Game.Game -> Evergreen.V12.Game.Game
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
    , dares = []
    , offer = Nothing
    , taken = []
    }


migrate_Game_Job : Evergreen.V10.Game.Job -> Evergreen.V12.Game.Job
migrate_Game_Job old =
    case old of
        Evergreen.V10.Game.PicksRide ->
            Evergreen.V12.Game.PicksRide

        Evergreen.V10.Game.PicksColor ->
            Evergreen.V12.Game.PicksColor

        Evergreen.V10.Game.PicksName ->
            Evergreen.V12.Game.PicksName


migrate_Game_LastTurn : Evergreen.V10.Game.LastTurn -> Evergreen.V12.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V10.Game.Mode -> Evergreen.V12.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V10.Game.Fishbowl ->
            Evergreen.V12.Game.Fishbowl

        Evergreen.V10.Game.Things ->
            Evergreen.V12.Game.Things

        Evergreen.V10.Game.DeepDown ->
            Evergreen.V12.Game.DeepDown


migrate_Game_Phase : Evergreen.V10.Game.Phase -> Evergreen.V12.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V10.Game.Lobby ->
            Evergreen.V12.Game.Lobby

        Evergreen.V10.Game.Playing p0 ->
            Evergreen.V12.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V10.Game.PlayingThings p0 ->
            Evergreen.V12.Game.PlayingThings (p0 |> migrate_Things_Game)

        Evergreen.V10.Game.PlayingDeep p0 ->
            Evergreen.V12.Game.PlayingDeep (p0 |> migrate_Deep_Game)


migrate_Game_Player : Evergreen.V10.Game.Player -> Evergreen.V12.Game.Player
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


migrate_Game_Room : Evergreen.V10.Game.Room -> Evergreen.V12.Game.Room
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
    , pairsSeen = old.pairsSeen
    , firstTo = old.firstTo
    , theft = old.theft |> Maybe.map migrate_Game_Theft
    , thefts = old.thefts
    , rides = old.rides |> Dict.map (\_ -> migrate_Rides_Ride)
    , colors = old.colors |> List.map migrate_TeamColor_TeamColor
    }


migrate_Game_Stage : Evergreen.V10.Game.Stage -> Evergreen.V12.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V10.Game.Between ->
            Evergreen.V12.Game.Between

        Evergreen.V10.Game.Ready p0 ->
            Evergreen.V12.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V10.Game.Guessing p0 ->
            Evergreen.V12.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V10.Game.RoundBreak p0 ->
            Evergreen.V12.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V10.Game.Over ->
            Evergreen.V12.Game.Over


migrate_Game_Theft : Evergreen.V10.Game.Theft -> Evergreen.V12.Game.Theft
migrate_Game_Theft old =
    { thief = old.thief
    , victim = old.victim
    , hat = old.hat |> migrate_Hats_Hat
    }


migrate_Game_Turn : Evergreen.V10.Game.Turn -> Evergreen.V12.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_Hats_Hat : Evergreen.V10.Hats.Hat -> Evergreen.V12.Hats.Hat
migrate_Hats_Hat old =
    case old of
        Evergreen.V10.Hats.Bowler ->
            Evergreen.V12.Hats.Bowler

        Evergreen.V10.Hats.Beret ->
            Evergreen.V12.Hats.Beret

        Evergreen.V10.Hats.Stetson ->
            Evergreen.V12.Hats.Stetson

        Evergreen.V10.Hats.FlatCap ->
            Evergreen.V12.Hats.FlatCap

        Evergreen.V10.Hats.Beanie ->
            Evergreen.V12.Hats.Beanie

        Evergreen.V10.Hats.CaptainsCap ->
            Evergreen.V12.Hats.CaptainsCap

        Evergreen.V10.Hats.SantaHat ->
            Evergreen.V12.Hats.SantaHat


migrate_Rides_Ride : Evergreen.V10.Rides.Ride -> Evergreen.V12.Rides.Ride
migrate_Rides_Ride old =
    case old of
        Evergreen.V10.Rides.PirateShip ->
            Evergreen.V12.Rides.PirateShip

        Evergreen.V10.Rides.Submarine ->
            Evergreen.V12.Rides.Submarine

        Evergreen.V10.Rides.Canoe ->
            Evergreen.V12.Rides.Canoe

        Evergreen.V10.Rides.Bathtub ->
            Evergreen.V12.Rides.Bathtub

        Evergreen.V10.Rides.Couch ->
            Evergreen.V12.Rides.Couch


migrate_RoomView_Boat : Evergreen.V10.RoomView.Boat -> Evergreen.V12.RoomView.Boat
migrate_RoomView_Boat old =
    { team = old.team
    , color = old.color |> migrate_TeamColor_TeamColor
    , ride = old.ride |> Maybe.map migrate_Rides_Ride
    , captain = old.captain
    , painter = old.painter
    , namer = old.namer
    , upForGrabs = old.upForGrabs |> List.map migrate_Game_Job
    }


migrate_RoomView_GameView : Evergreen.V10.RoomView.GameView -> Evergreen.V12.RoomView.GameView
migrate_RoomView_GameView old =
    { round = old.round
    , wordsLeft = old.wordsLeft
    , wordsTotal = old.wordsTotal
    , scores = old.scores |> List.map migrate_RoomView_Score
    , upTeam = old.upTeam
    , suggested = old.suggested
    , nextTurnMs = old.nextTurnMs
    , last = old.last |> Maybe.map migrate_RoomView_LastTurnView
    , played = Nothing
    , intro = Nothing
    , history = old.history
    , moment = old.moment |> migrate_RoomView_Moment
    , dares = Nothing
    , dareInPlay = Nothing
    , toJudge = Nothing
    , judged = Nothing
    }


migrate_RoomView_LastTurnView : Evergreen.V10.RoomView.LastTurnView -> Evergreen.V12.RoomView.LastTurnView
migrate_RoomView_LastTurnView old =
    { team = old.team
    , player = old.player
    , guessed = old.guessed
    , canFix = old.canFix
    , wordInPlay = old.wordInPlay
    , sameRound = old.sameRound
    , remark = old.remark |> Maybe.map migrate_Awards_Award
    }


migrate_RoomView_Mine : Evergreen.V10.RoomView.Mine -> Evergreen.V12.RoomView.Mine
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


migrate_RoomView_Moment : Evergreen.V10.RoomView.Moment -> Evergreen.V12.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V10.RoomView.BetweenTurns ->
            Evergreen.V12.RoomView.BetweenTurns

        Evergreen.V10.RoomView.GettingReady p0 ->
            Evergreen.V12.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V10.RoomView.Guessing p0 ->
            Evergreen.V12.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V10.RoomView.BetweenRounds p0 ->
            Evergreen.V12.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V10.RoomView.GameOver ->
            Evergreen.V12.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V10.RoomView.Person -> Evergreen.V12.RoomView.Person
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


migrate_RoomView_RoomView : Evergreen.V10.RoomView.RoomView -> Evergreen.V12.RoomView.RoomView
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
    , deep = old.deep |> Maybe.map migrate_DeepView_DeepView
    , firstTo = old.firstTo
    }


migrate_RoomView_Score : Evergreen.V10.RoomView.Score -> Evergreen.V12.RoomView.Score
migrate_RoomView_Score old =
    { team = old.team
    , rounds = old.rounds
    , corrections = old.corrections
    , dares = 0
    , total = old.total
    , gained = old.gained
    , fromDares = 0
    , ledBefore = old.ledBefore
    }


migrate_RoomView_TurnView : Evergreen.V10.RoomView.TurnView -> Evergreen.V12.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_TeamColor_TeamColor : Evergreen.V10.TeamColor.TeamColor -> Evergreen.V12.TeamColor.TeamColor
migrate_TeamColor_TeamColor old =
    case old of
        Evergreen.V10.TeamColor.Coral ->
            Evergreen.V12.TeamColor.Coral

        Evergreen.V10.TeamColor.Lagoon ->
            Evergreen.V12.TeamColor.Lagoon

        Evergreen.V10.TeamColor.Kelp ->
            Evergreen.V12.TeamColor.Kelp

        Evergreen.V10.TeamColor.Moonlight ->
            Evergreen.V12.TeamColor.Moonlight

        Evergreen.V10.TeamColor.Flamingo ->
            Evergreen.V12.TeamColor.Flamingo

        Evergreen.V10.TeamColor.Tangerine ->
            Evergreen.V12.TeamColor.Tangerine


migrate_ThingsView_Moment : Evergreen.V10.ThingsView.Moment -> Evergreen.V12.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V10.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V12.ThingsView.ChoosingPrompt p0

        Evergreen.V10.ThingsView.WritingAnswers p0 ->
            Evergreen.V12.ThingsView.WritingAnswers p0

        Evergreen.V10.ThingsView.ReadingAnswers p0 ->
            Evergreen.V12.ThingsView.ReadingAnswers p0

        Evergreen.V10.ThingsView.GameOver ->
            Evergreen.V12.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V10.ThingsView.ThingsView -> Evergreen.V12.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V10.Things.Action -> Evergreen.V12.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V10.Things.ClaimJudge ->
            Evergreen.V12.Things.ClaimJudge

        Evergreen.V10.Things.ReleaseJudge ->
            Evergreen.V12.Things.ReleaseJudge

        Evergreen.V10.Things.SetJudge p0 ->
            Evergreen.V12.Things.SetJudge p0

        Evergreen.V10.Things.PickPrompt p0 ->
            Evergreen.V12.Things.PickPrompt p0

        Evergreen.V10.Things.OtherPrompts ->
            Evergreen.V12.Things.OtherPrompts

        Evergreen.V10.Things.ChangePrompt ->
            Evergreen.V12.Things.ChangePrompt

        Evergreen.V10.Things.WriteAnswer p0 p1 ->
            Evergreen.V12.Things.WriteAnswer p0 p1

        Evergreen.V10.Things.EditAnswer p0 ->
            Evergreen.V12.Things.EditAnswer p0

        Evergreen.V10.Things.StartReading ->
            Evergreen.V12.Things.StartReading

        Evergreen.V10.Things.Award p0 p1 ->
            Evergreen.V12.Things.Award p0 p1

        Evergreen.V10.Things.NextPrompt ->
            Evergreen.V12.Things.NextPrompt

        Evergreen.V10.Things.AdjustPoints p0 p1 ->
            Evergreen.V12.Things.AdjustPoints p0 p1

        Evergreen.V10.Things.Finish ->
            Evergreen.V12.Things.Finish


migrate_Things_Game : Evergreen.V10.Things.Game -> Evergreen.V12.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Stage : Evergreen.V10.Things.Stage -> Evergreen.V12.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V10.Things.Choosing p0 ->
            Evergreen.V12.Things.Choosing p0

        Evergreen.V10.Things.Writing p0 ->
            Evergreen.V12.Things.Writing p0

        Evergreen.V10.Things.Reading p0 ->
            Evergreen.V12.Things.Reading p0

        Evergreen.V10.Things.Over ->
            Evergreen.V12.Things.Over


migrate_Things_State : Evergreen.V10.Things.State -> Evergreen.V12.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = old.log
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_BackendMsg : Evergreen.V10.Types.BackendMsg -> Evergreen.V12.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V10.Types.Connected p0 p1 ->
            Evergreen.V12.Types.Connected p0 p1

        Evergreen.V10.Types.Disconnected p0 p1 ->
            Evergreen.V12.Types.Disconnected p0 p1

        Evergreen.V10.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V12.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V10.Types.CheckedClocks p0 ->
            Evergreen.V12.Types.CheckedClocks p0


migrate_Types_FrontendMsg : Evergreen.V10.Types.FrontendMsg -> Evergreen.V12.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V10.Types.UrlClicked p0 ->
            Evergreen.V12.Types.UrlClicked p0

        Evergreen.V10.Types.UrlChanged p0 ->
            Evergreen.V12.Types.UrlChanged p0

        Evergreen.V10.Types.Started p0 ->
            Evergreen.V12.Types.Started p0

        Evergreen.V10.Types.Ticked p0 ->
            Evergreen.V12.Types.Ticked p0

        Evergreen.V10.Types.Received p0 p1 ->
            Evergreen.V12.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V10.Types.PressedCreateRoom ->
            Evergreen.V12.Types.PressedCreateRoom

        Evergreen.V10.Types.TypedCode p0 ->
            Evergreen.V12.Types.TypedCode p0

        Evergreen.V10.Types.PressedOpenCode ->
            Evergreen.V12.Types.PressedOpenCode

        Evergreen.V10.Types.TypedName p0 ->
            Evergreen.V12.Types.TypedName p0

        Evergreen.V10.Types.PickedCreature p0 ->
            Evergreen.V12.Types.PickedCreature p0

        Evergreen.V10.Types.ShowedOff p0 ->
            Evergreen.V12.Types.ShowedOff p0

        Evergreen.V10.Types.PressedJoin ->
            Evergreen.V12.Types.PressedJoin

        Evergreen.V10.Types.PressedWatch ->
            Evergreen.V12.Types.PressedWatch

        Evergreen.V10.Types.PressedAddPerson ->
            Evergreen.V12.Types.PressedAddPerson

        Evergreen.V10.Types.PressedCancelAdd ->
            Evergreen.V12.Types.PressedCancelAdd

        Evergreen.V10.Types.TypedWord p0 p1 p2 ->
            Evergreen.V12.Types.TypedWord p0 p1 p2

        Evergreen.V10.Types.TypedPrompt p0 ->
            Evergreen.V12.Types.TypedPrompt p0

        Evergreen.V10.Types.TypedAnswer p0 p1 ->
            Evergreen.V12.Types.TypedAnswer p0 p1

        Evergreen.V10.Types.PressedAnswer p0 ->
            Evergreen.V12.Types.PressedAnswer p0

        Evergreen.V10.Types.PressedAnswerCard p0 ->
            Evergreen.V12.Types.PressedAnswerCard p0

        Evergreen.V10.Types.PressedShare p0 ->
            Evergreen.V12.Types.PressedShare p0

        Evergreen.V10.Types.PressedMute ->
            Evergreen.V12.Types.PressedMute

        Evergreen.V10.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V12.Types.PressedRenameTeam p0 p1

        Evergreen.V10.Types.TypedTeamName p0 ->
            Evergreen.V12.Types.TypedTeamName p0

        Evergreen.V10.Types.PressedSaveTeamName ->
            Evergreen.V12.Types.PressedSaveTeamName

        Evergreen.V10.Types.PressedHost ->
            Evergreen.V12.Types.PressedHost

        Evergreen.V10.Types.PickedHostTab p0 ->
            Evergreen.V12.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V10.Types.PressedPerson p0 ->
            Evergreen.V12.Types.PressedPerson p0

        Evergreen.V10.Types.Asked p0 ->
            Evergreen.V12.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V10.Types.Did p0 ->
            Evergreen.V12.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V10.Types.ChangedMind ->
            Evergreen.V12.Types.ChangedMind

        Evergreen.V10.Types.PressedSkipTitles ->
            Evergreen.V12.Types.PressedSkipTitles

        Evergreen.V10.Types.GrabbedDepth p0 ->
            Evergreen.V12.Types.GrabbedDepth p0

        Evergreen.V10.Types.DraggedDepth p0 ->
            Evergreen.V12.Types.DraggedDepth p0

        Evergreen.V10.Types.LetGoOfDepth ->
            Evergreen.V12.Types.LetGoOfDepth

        Evergreen.V10.Types.NudgedDepth p0 ->
            Evergreen.V12.Types.NudgedDepth p0

        Evergreen.V10.Types.PointedFlashlight p0 ->
            Evergreen.V12.Types.PointedFlashlight p0

        Evergreen.V10.Types.KeepsStill p0 ->
            Evergreen.V12.Types.KeepsStill p0


migrate_Types_HostTab : Evergreen.V10.Types.HostTab -> Evergreen.V12.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V10.Types.NowTab ->
            Evergreen.V12.Types.NowTab

        Evergreen.V10.Types.PeopleTab ->
            Evergreen.V12.Types.PeopleTab

        Evergreen.V10.Types.GameTab ->
            Evergreen.V12.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V10.Types.RoomStatus -> Evergreen.V12.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V10.Types.NoRoom ->
            Evergreen.V12.Types.NoRoom

        Evergreen.V10.Types.Opening p0 ->
            Evergreen.V12.Types.Opening p0

        Evergreen.V10.Types.Missing p0 ->
            Evergreen.V12.Types.Missing p0

        Evergreen.V10.Types.InRoom p0 ->
            Evergreen.V12.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V10.Types.MeetingRegulars p0 ->
            Evergreen.V12.Types.MeetingRegulars p0


migrate_Types_ToBackend : Evergreen.V10.Types.ToBackend -> Evergreen.V12.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V10.Types.CreateRoom ->
            Evergreen.V12.Types.CreateRoom

        Evergreen.V10.Types.OpenRoom p0 ->
            Evergreen.V12.Types.OpenRoom p0

        Evergreen.V10.Types.Do p0 p1 ->
            Evergreen.V12.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_ToFrontend : Evergreen.V10.Types.ToFrontend -> Evergreen.V12.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V10.Types.Hello ->
            Evergreen.V12.Types.Hello

        Evergreen.V10.Types.RoomIs p0 ->
            Evergreen.V12.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V10.Types.NoSuchRoom p0 ->
            Evergreen.V12.Types.NoSuchRoom p0
