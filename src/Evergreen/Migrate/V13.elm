module Evergreen.Migrate.V13 exposing (..)

{-| There is a pirate hat to steal, Santa's sleigh to ride in, and a parrotfish to
be. Rooms carry on where they were, with the hats and rides they already have.
-}

import Dict
import Evergreen.V12.Awards
import Evergreen.V12.Deep
import Evergreen.V12.DeepView
import Evergreen.V12.Depths
import Evergreen.V12.Game
import Evergreen.V12.Hats
import Evergreen.V12.Recap
import Evergreen.V12.Rides
import Evergreen.V12.RoomView
import Evergreen.V12.TeamColor
import Evergreen.V12.Things
import Evergreen.V12.ThingsView
import Evergreen.V12.Types
import Evergreen.V13.Awards
import Evergreen.V13.Deep
import Evergreen.V13.DeepView
import Evergreen.V13.Depths
import Evergreen.V13.Game
import Evergreen.V13.Hats
import Evergreen.V13.Recap
import Evergreen.V13.Rides
import Evergreen.V13.RoomView
import Evergreen.V13.TeamColor
import Evergreen.V13.Things
import Evergreen.V13.ThingsView
import Evergreen.V13.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe


frontendModel : Evergreen.V12.Types.FrontendModel -> ModelMigration Evergreen.V13.Types.FrontendModel Evergreen.V13.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V12.Types.BackendModel -> ModelMigration Evergreen.V13.Types.BackendModel Evergreen.V13.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V12.Types.FrontendMsg -> MsgMigration Evergreen.V13.Types.FrontendMsg Evergreen.V13.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V12.Types.ToBackend -> MsgMigration Evergreen.V13.Types.ToBackend Evergreen.V13.Types.BackendMsg
toBackend old =
    MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V12.Types.BackendMsg -> MsgMigration Evergreen.V13.Types.BackendMsg Evergreen.V13.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V12.Types.ToFrontend -> MsgMigration Evergreen.V13.Types.ToFrontend Evergreen.V13.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V12.Types.BackendModel -> Evergreen.V13.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V12.Types.FrontendModel -> Evergreen.V13.Types.FrontendModel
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
    , recap =
        old.recap
            |> Maybe.map
                (\rec ->
                    { from = rec.from
                    , about = rec.about |> migrate_Recap_Recap
                    }
                )
    , renaming = old.renaming
    , aiming = old.aiming
    , way = old.way
    , diveFrom = old.diveFrom
    , keepStill = old.keepStill
    }


migrate_Awards_Award : Evergreen.V12.Awards.Award -> Evergreen.V13.Awards.Award
migrate_Awards_Award old =
    { player = old.player
    , title = old.title |> migrate_Awards_Title
    , count = old.count
    , other = old.other
    , word = old.word
    }


migrate_Awards_Title : Evergreen.V12.Awards.Title -> Evergreen.V13.Awards.Title
migrate_Awards_Title old =
    case old of
        Evergreen.V12.Awards.EvilGenius ->
            Evergreen.V13.Awards.EvilGenius

        Evergreen.V12.Awards.SlowBurn ->
            Evergreen.V13.Awards.SlowBurn

        Evergreen.V12.Awards.BuzzerBeater ->
            Evergreen.V13.Awards.BuzzerBeater

        Evergreen.V12.Awards.PickyEater ->
            Evergreen.V13.Awards.PickyEater

        Evergreen.V12.Awards.OnARoll ->
            Evergreen.V13.Awards.OnARoll

        Evergreen.V12.Awards.TheCloser ->
            Evergreen.V13.Awards.TheCloser

        Evergreen.V12.Awards.QuickCatch ->
            Evergreen.V13.Awards.QuickCatch

        Evergreen.V12.Awards.FastestFins ->
            Evergreen.V13.Awards.FastestFins

        Evergreen.V12.Awards.MindReader ->
            Evergreen.V13.Awards.MindReader

        Evergreen.V12.Awards.SoftTouch ->
            Evergreen.V13.Awards.SoftTouch

        Evergreen.V12.Awards.LikeClockwork ->
            Evergreen.V13.Awards.LikeClockwork

        Evergreen.V12.Awards.CleanPlate ->
            Evergreen.V13.Awards.CleanPlate

        Evergreen.V12.Awards.MostlyHarmless ->
            Evergreen.V13.Awards.MostlyHarmless

        Evergreen.V12.Awards.SecretWeapon ->
            Evergreen.V13.Awards.SecretWeapon

        Evergreen.V12.Awards.Daredevil ->
            Evergreen.V13.Awards.Daredevil

        Evergreen.V12.Awards.WorthAShot ->
            Evergreen.V13.Awards.WorthAShot

        Evergreen.V12.Awards.PokerFace ->
            Evergreen.V13.Awards.PokerFace

        Evergreen.V12.Awards.Ghost ->
            Evergreen.V13.Awards.Ghost

        Evergreen.V12.Awards.KnowsTooMuch ->
            Evergreen.V13.Awards.KnowsTooMuch

        Evergreen.V12.Awards.OpenBook ->
            Evergreen.V13.Awards.OpenBook

        Evergreen.V12.Awards.HouseholdName ->
            Evergreen.V13.Awards.HouseholdName

        Evergreen.V12.Awards.QuickDraw ->
            Evergreen.V13.Awards.QuickDraw

        Evergreen.V12.Awards.WideNet ->
            Evergreen.V13.Awards.WideNet

        Evergreen.V12.Awards.Bloodhound ->
            Evergreen.V13.Awards.Bloodhound

        Evergreen.V12.Awards.FashionablyLate ->
            Evergreen.V13.Awards.FashionablyLate

        Evergreen.V12.Awards.HereComesTheJudge ->
            Evergreen.V13.Awards.HereComesTheJudge

        Evergreen.V12.Awards.HereForTheSnacks ->
            Evergreen.V13.Awards.HereForTheSnacks

        Evergreen.V12.Awards.Lighthouse ->
            Evergreen.V13.Awards.Lighthouse

        Evergreen.V12.Awards.SpotOn ->
            Evergreen.V13.Awards.SpotOn

        Evergreen.V12.Awards.HomingPigeon ->
            Evergreen.V13.Awards.HomingPigeon

        Evergreen.V12.Awards.TreasureMap ->
            Evergreen.V13.Awards.TreasureMap

        Evergreen.V12.Awards.Cannonball ->
            Evergreen.V13.Awards.Cannonball

        Evergreen.V12.Awards.DeepThinker ->
            Evergreen.V13.Awards.DeepThinker

        Evergreen.V12.Awards.DeepEnd ->
            Evergreen.V13.Awards.DeepEnd

        Evergreen.V12.Awards.ShallowEnd ->
            Evergreen.V13.Awards.ShallowEnd

        Evergreen.V12.Awards.ColdFeet ->
            Evergreen.V13.Awards.ColdFeet

        Evergreen.V12.Awards.ShowPony ->
            Evergreen.V13.Awards.ShowPony

        Evergreen.V12.Awards.NoDrama ->
            Evergreen.V13.Awards.NoDrama


migrate_DeepView_DeepView : Evergreen.V12.DeepView.DeepView -> Evergreen.V13.DeepView.DeepView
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


migrate_DeepView_Moment : Evergreen.V12.DeepView.Moment -> Evergreen.V13.DeepView.Moment
migrate_DeepView_Moment old =
    case old of
        Evergreen.V12.DeepView.NextUp ->
            Evergreen.V13.DeepView.NextUp

        Evergreen.V12.DeepView.Choosing p0 ->
            Evergreen.V13.DeepView.Choosing p0

        Evergreen.V12.DeepView.Lighting p0 ->
            Evergreen.V13.DeepView.Lighting p0

        Evergreen.V12.DeepView.Revealed ->
            Evergreen.V13.DeepView.Revealed

        Evergreen.V12.DeepView.GameOver ->
            Evergreen.V13.DeepView.GameOver


migrate_Deep_Action : Evergreen.V12.Deep.Action -> Evergreen.V13.Deep.Action
migrate_Deep_Action old =
    case old of
        Evergreen.V12.Deep.ClaimHiding ->
            Evergreen.V13.Deep.ClaimHiding

        Evergreen.V12.Deep.ReleaseHiding ->
            Evergreen.V13.Deep.ReleaseHiding

        Evergreen.V12.Deep.PickHider p0 ->
            Evergreen.V13.Deep.PickHider p0

        Evergreen.V12.Deep.SetHider p0 ->
            Evergreen.V13.Deep.SetHider p0

        Evergreen.V12.Deep.OtherWords ->
            Evergreen.V13.Deep.OtherWords

        Evergreen.V12.Deep.SaidIt ->
            Evergreen.V13.Deep.SaidIt

        Evergreen.V12.Deep.PutAway ->
            Evergreen.V13.Deep.PutAway

        Evergreen.V12.Deep.Aim p0 ->
            Evergreen.V13.Deep.Aim p0

        Evergreen.V12.Deep.Dive p0 ->
            Evergreen.V13.Deep.Dive p0

        Evergreen.V12.Deep.Shine p0 ->
            Evergreen.V13.Deep.Shine p0

        Evergreen.V12.Deep.NextClue ->
            Evergreen.V13.Deep.NextClue

        Evergreen.V12.Deep.SkipClue ->
            Evergreen.V13.Deep.SkipClue

        Evergreen.V12.Deep.DiveAgain ->
            Evergreen.V13.Deep.DiveAgain

        Evergreen.V12.Deep.AdjustPoints p0 p1 ->
            Evergreen.V13.Deep.AdjustPoints p0 p1

        Evergreen.V12.Deep.Finish ->
            Evergreen.V13.Deep.Finish


migrate_Deep_Game : Evergreen.V12.Deep.Game -> Evergreen.V13.Deep.Game
migrate_Deep_Game old =
    { state = old.state |> migrate_Deep_State
    , history = old.history |> List.map migrate_Deep_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Deep_Stage : Evergreen.V12.Deep.Stage -> Evergreen.V13.Deep.Stage
migrate_Deep_Stage old =
    case old of
        Evergreen.V12.Deep.Hiding ->
            Evergreen.V13.Deep.Hiding

        Evergreen.V12.Deep.Diving p0 ->
            Evergreen.V13.Deep.Diving p0

        Evergreen.V12.Deep.Pointing p0 ->
            Evergreen.V13.Deep.Pointing p0

        Evergreen.V12.Deep.Found ->
            Evergreen.V13.Deep.Found

        Evergreen.V12.Deep.Over ->
            Evergreen.V13.Deep.Over


migrate_Deep_State : Evergreen.V12.Deep.State -> Evergreen.V13.Deep.State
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


migrate_Depths_Pair : Evergreen.V12.Depths.Pair -> Evergreen.V13.Depths.Pair
migrate_Depths_Pair old =
    old


migrate_Game_Action : Evergreen.V12.Game.Action -> Evergreen.V13.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V12.Game.ChooseMode p0 ->
            Evergreen.V13.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V12.Game.SwitchTo p0 ->
            Evergreen.V13.Game.SwitchTo (p0 |> migrate_Game_Mode)

        Evergreen.V12.Game.InThings p0 ->
            Evergreen.V13.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V12.Game.InDeep p0 ->
            Evergreen.V13.Game.InDeep (p0 |> migrate_Deep_Action)

        Evergreen.V12.Game.SetFirstTo p0 ->
            Evergreen.V13.Game.SetFirstTo p0

        Evergreen.V12.Game.Join p0 p1 ->
            Evergreen.V13.Game.Join p0 p1

        Evergreen.V12.Game.Rename p0 p1 ->
            Evergreen.V13.Game.Rename p0 p1

        Evergreen.V12.Game.SetEmblem p0 p1 ->
            Evergreen.V13.Game.SetEmblem p0 p1

        Evergreen.V12.Game.SetWord p0 p1 p2 ->
            Evergreen.V13.Game.SetWord p0 p1 p2

        Evergreen.V12.Game.Finalize p0 ->
            Evergreen.V13.Game.Finalize p0

        Evergreen.V12.Game.Unfinalize p0 ->
            Evergreen.V13.Game.Unfinalize p0

        Evergreen.V12.Game.RemovePlayer p0 ->
            Evergreen.V13.Game.RemovePlayer p0

        Evergreen.V12.Game.MovePlayer p0 p1 ->
            Evergreen.V13.Game.MovePlayer p0 p1

        Evergreen.V12.Game.ShuffleTeams ->
            Evergreen.V13.Game.ShuffleTeams

        Evergreen.V12.Game.SetTeamCount p0 ->
            Evergreen.V13.Game.SetTeamCount p0

        Evergreen.V12.Game.RenameTeam p0 p1 ->
            Evergreen.V13.Game.RenameTeam p0 p1

        Evergreen.V12.Game.LetTeamBehindStart p0 ->
            Evergreen.V13.Game.LetTeamBehindStart p0

        Evergreen.V12.Game.ShowOff p0 ->
            Evergreen.V13.Game.ShowOff p0

        Evergreen.V12.Game.StealHat p0 p1 ->
            Evergreen.V13.Game.StealHat p0 p1

        Evergreen.V12.Game.PickRide p0 p1 ->
            Evergreen.V13.Game.PickRide p0 (p1 |> migrate_Rides_Ride)

        Evergreen.V12.Game.PickColor p0 p1 ->
            Evergreen.V13.Game.PickColor p0 (p1 |> migrate_TeamColor_TeamColor)

        Evergreen.V12.Game.SetWordsPerPlayer p0 ->
            Evergreen.V13.Game.SetWordsPerPlayer p0

        Evergreen.V12.Game.StartGame ->
            Evergreen.V13.Game.StartGame

        Evergreen.V12.Game.ClaimClues ->
            Evergreen.V13.Game.ClaimClues

        Evergreen.V12.Game.PickClueGiver p0 ->
            Evergreen.V13.Game.PickClueGiver p0

        Evergreen.V12.Game.ReleaseClues ->
            Evergreen.V13.Game.ReleaseClues

        Evergreen.V12.Game.StartClock ->
            Evergreen.V13.Game.StartClock

        Evergreen.V12.Game.OfferDare p0 p1 ->
            Evergreen.V13.Game.OfferDare p0 p1

        Evergreen.V12.Game.WithdrawDare ->
            Evergreen.V13.Game.WithdrawDare

        Evergreen.V12.Game.TakeDare ->
            Evergreen.V13.Game.TakeDare

        Evergreen.V12.Game.JudgeDare p0 ->
            Evergreen.V13.Game.JudgeDare p0

        Evergreen.V12.Game.Guessed p0 ->
            Evergreen.V13.Game.Guessed p0

        Evergreen.V12.Game.Skip p0 ->
            Evergreen.V13.Game.Skip p0

        Evergreen.V12.Game.UndoGuess ->
            Evergreen.V13.Game.UndoGuess

        Evergreen.V12.Game.Pause ->
            Evergreen.V13.Game.Pause

        Evergreen.V12.Game.Resume ->
            Evergreen.V13.Game.Resume

        Evergreen.V12.Game.AdjustTime p0 ->
            Evergreen.V13.Game.AdjustTime p0

        Evergreen.V12.Game.EndTurn ->
            Evergreen.V13.Game.EndTurn

        Evergreen.V12.Game.ReopenTurn ->
            Evergreen.V13.Game.ReopenTurn

        Evergreen.V12.Game.CountInPlay ->
            Evergreen.V13.Game.CountInPlay

        Evergreen.V12.Game.TakeBack p0 ->
            Evergreen.V13.Game.TakeBack p0

        Evergreen.V12.Game.SetUpTeam p0 ->
            Evergreen.V13.Game.SetUpTeam p0

        Evergreen.V12.Game.AdjustScore p0 p1 ->
            Evergreen.V13.Game.AdjustScore p0 p1

        Evergreen.V12.Game.NextRound ->
            Evergreen.V13.Game.NextRound

        Evergreen.V12.Game.RestartRound ->
            Evergreen.V13.Game.RestartRound

        Evergreen.V12.Game.Undo ->
            Evergreen.V13.Game.Undo

        Evergreen.V12.Game.BackToLobby ->
            Evergreen.V13.Game.BackToLobby

        Evergreen.V12.Game.PlayAgain ->
            Evergreen.V13.Game.PlayAgain

        Evergreen.V12.Game.MakeHost p0 ->
            Evergreen.V13.Game.MakeHost p0

        Evergreen.V12.Game.BecomeHost ->
            Evergreen.V13.Game.BecomeHost


migrate_Game_Clock : Evergreen.V12.Game.Clock -> Evergreen.V13.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V12.Game.Running p0 ->
            Evergreen.V13.Game.Running p0

        Evergreen.V12.Game.Paused p0 ->
            Evergreen.V13.Game.Paused p0


migrate_Game_Game : Evergreen.V12.Game.Game -> Evergreen.V13.Game.Game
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
    , dares = old.dares
    , offer = old.offer
    , taken = old.taken
    }


migrate_Game_Job : Evergreen.V12.Game.Job -> Evergreen.V13.Game.Job
migrate_Game_Job old =
    case old of
        Evergreen.V12.Game.PicksRide ->
            Evergreen.V13.Game.PicksRide

        Evergreen.V12.Game.PicksColor ->
            Evergreen.V13.Game.PicksColor

        Evergreen.V12.Game.PicksName ->
            Evergreen.V13.Game.PicksName


migrate_Game_LastTurn : Evergreen.V12.Game.LastTurn -> Evergreen.V13.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V12.Game.Mode -> Evergreen.V13.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V12.Game.Fishbowl ->
            Evergreen.V13.Game.Fishbowl

        Evergreen.V12.Game.Things ->
            Evergreen.V13.Game.Things

        Evergreen.V12.Game.DeepDown ->
            Evergreen.V13.Game.DeepDown


migrate_Game_Phase : Evergreen.V12.Game.Phase -> Evergreen.V13.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V12.Game.Lobby ->
            Evergreen.V13.Game.Lobby

        Evergreen.V12.Game.Playing p0 ->
            Evergreen.V13.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V12.Game.PlayingThings p0 ->
            Evergreen.V13.Game.PlayingThings (p0 |> migrate_Things_Game)

        Evergreen.V12.Game.PlayingDeep p0 ->
            Evergreen.V13.Game.PlayingDeep (p0 |> migrate_Deep_Game)


migrate_Game_Player : Evergreen.V12.Game.Player -> Evergreen.V13.Game.Player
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


migrate_Game_Room : Evergreen.V12.Game.Room -> Evergreen.V13.Game.Room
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


migrate_Game_Stage : Evergreen.V12.Game.Stage -> Evergreen.V13.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V12.Game.Between ->
            Evergreen.V13.Game.Between

        Evergreen.V12.Game.Ready p0 ->
            Evergreen.V13.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V12.Game.Guessing p0 ->
            Evergreen.V13.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V12.Game.RoundBreak p0 ->
            Evergreen.V13.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V12.Game.LastDare ->
            Evergreen.V13.Game.LastDare

        Evergreen.V12.Game.Over ->
            Evergreen.V13.Game.Over


migrate_Game_Theft : Evergreen.V12.Game.Theft -> Evergreen.V13.Game.Theft
migrate_Game_Theft old =
    { thief = old.thief
    , victim = old.victim
    , hat = old.hat |> migrate_Hats_Hat
    }


migrate_Game_Turn : Evergreen.V12.Game.Turn -> Evergreen.V13.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_Hats_Hat : Evergreen.V12.Hats.Hat -> Evergreen.V13.Hats.Hat
migrate_Hats_Hat old =
    case old of
        Evergreen.V12.Hats.Bowler ->
            Evergreen.V13.Hats.Bowler

        Evergreen.V12.Hats.Beret ->
            Evergreen.V13.Hats.Beret

        Evergreen.V12.Hats.Stetson ->
            Evergreen.V13.Hats.Stetson

        Evergreen.V12.Hats.FlatCap ->
            Evergreen.V13.Hats.FlatCap

        Evergreen.V12.Hats.Beanie ->
            Evergreen.V13.Hats.Beanie

        Evergreen.V12.Hats.CaptainsCap ->
            Evergreen.V13.Hats.CaptainsCap

        Evergreen.V12.Hats.SantaHat ->
            Evergreen.V13.Hats.SantaHat


migrate_Recap_Recap : Evergreen.V12.Recap.Recap -> Evergreen.V13.Recap.Recap
migrate_Recap_Recap old =
    { why = old.why |> migrate_Recap_Why
    , was = old.was
    }


migrate_Recap_Why : Evergreen.V12.Recap.Why -> Evergreen.V13.Recap.Why
migrate_Recap_Why old =
    case old of
        Evergreen.V12.Recap.Started ->
            Evergreen.V13.Recap.Started

        Evergreen.V12.Recap.TurnEnded ->
            Evergreen.V13.Recap.TurnEnded

        Evergreen.V12.Recap.DareJudged ->
            Evergreen.V13.Recap.DareJudged


migrate_Rides_Ride : Evergreen.V12.Rides.Ride -> Evergreen.V13.Rides.Ride
migrate_Rides_Ride old =
    case old of
        Evergreen.V12.Rides.PirateShip ->
            Evergreen.V13.Rides.PirateShip

        Evergreen.V12.Rides.Submarine ->
            Evergreen.V13.Rides.Submarine

        Evergreen.V12.Rides.Canoe ->
            Evergreen.V13.Rides.Canoe

        Evergreen.V12.Rides.Bathtub ->
            Evergreen.V13.Rides.Bathtub

        Evergreen.V12.Rides.Couch ->
            Evergreen.V13.Rides.Couch


migrate_RoomView_Boat : Evergreen.V12.RoomView.Boat -> Evergreen.V13.RoomView.Boat
migrate_RoomView_Boat old =
    { team = old.team
    , color = old.color |> migrate_TeamColor_TeamColor
    , ride = old.ride |> Maybe.map migrate_Rides_Ride
    , captain = old.captain
    , painter = old.painter
    , namer = old.namer
    , upForGrabs = old.upForGrabs |> List.map migrate_Game_Job
    }


migrate_RoomView_GameView : Evergreen.V12.RoomView.GameView -> Evergreen.V13.RoomView.GameView
migrate_RoomView_GameView old =
    { round = old.round
    , wordsLeft = old.wordsLeft
    , wordsTotal = old.wordsTotal
    , scores = old.scores
    , upTeam = old.upTeam
    , suggested = old.suggested
    , nextTurnMs = old.nextTurnMs
    , last = old.last |> Maybe.map migrate_RoomView_LastTurnView
    , played = old.played
    , intro = old.intro
    , history = old.history
    , moment = old.moment |> migrate_RoomView_Moment
    , dares = old.dares
    , dareInPlay = old.dareInPlay
    , toJudge = old.toJudge
    , judged = old.judged
    }


migrate_RoomView_LastTurnView : Evergreen.V12.RoomView.LastTurnView -> Evergreen.V13.RoomView.LastTurnView
migrate_RoomView_LastTurnView old =
    { team = old.team
    , player = old.player
    , guessed = old.guessed
    , canFix = old.canFix
    , wordInPlay = old.wordInPlay
    , sameRound = old.sameRound
    , remark = old.remark |> Maybe.map migrate_Awards_Award
    }


migrate_RoomView_Mine : Evergreen.V12.RoomView.Mine -> Evergreen.V13.RoomView.Mine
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


migrate_RoomView_Moment : Evergreen.V12.RoomView.Moment -> Evergreen.V13.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V12.RoomView.BetweenTurns ->
            Evergreen.V13.RoomView.BetweenTurns

        Evergreen.V12.RoomView.GettingReady p0 ->
            Evergreen.V13.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V12.RoomView.Guessing p0 ->
            Evergreen.V13.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V12.RoomView.BetweenRounds p0 ->
            Evergreen.V13.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V12.RoomView.SettlingTheLastDare ->
            Evergreen.V13.RoomView.SettlingTheLastDare

        Evergreen.V12.RoomView.GameOver ->
            Evergreen.V13.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V12.RoomView.Person -> Evergreen.V13.RoomView.Person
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


migrate_RoomView_RoomView : Evergreen.V12.RoomView.RoomView -> Evergreen.V13.RoomView.RoomView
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


migrate_RoomView_TurnView : Evergreen.V12.RoomView.TurnView -> Evergreen.V13.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_TeamColor_TeamColor : Evergreen.V12.TeamColor.TeamColor -> Evergreen.V13.TeamColor.TeamColor
migrate_TeamColor_TeamColor old =
    case old of
        Evergreen.V12.TeamColor.Coral ->
            Evergreen.V13.TeamColor.Coral

        Evergreen.V12.TeamColor.Lagoon ->
            Evergreen.V13.TeamColor.Lagoon

        Evergreen.V12.TeamColor.Kelp ->
            Evergreen.V13.TeamColor.Kelp

        Evergreen.V12.TeamColor.Moonlight ->
            Evergreen.V13.TeamColor.Moonlight

        Evergreen.V12.TeamColor.Flamingo ->
            Evergreen.V13.TeamColor.Flamingo

        Evergreen.V12.TeamColor.Tangerine ->
            Evergreen.V13.TeamColor.Tangerine


migrate_ThingsView_Moment : Evergreen.V12.ThingsView.Moment -> Evergreen.V13.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V12.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V13.ThingsView.ChoosingPrompt p0

        Evergreen.V12.ThingsView.WritingAnswers p0 ->
            Evergreen.V13.ThingsView.WritingAnswers p0

        Evergreen.V12.ThingsView.ReadingAnswers p0 ->
            Evergreen.V13.ThingsView.ReadingAnswers p0

        Evergreen.V12.ThingsView.GameOver ->
            Evergreen.V13.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V12.ThingsView.ThingsView -> Evergreen.V13.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V12.Things.Action -> Evergreen.V13.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V12.Things.ClaimJudge ->
            Evergreen.V13.Things.ClaimJudge

        Evergreen.V12.Things.ReleaseJudge ->
            Evergreen.V13.Things.ReleaseJudge

        Evergreen.V12.Things.SetJudge p0 ->
            Evergreen.V13.Things.SetJudge p0

        Evergreen.V12.Things.PickPrompt p0 ->
            Evergreen.V13.Things.PickPrompt p0

        Evergreen.V12.Things.OtherPrompts ->
            Evergreen.V13.Things.OtherPrompts

        Evergreen.V12.Things.ChangePrompt ->
            Evergreen.V13.Things.ChangePrompt

        Evergreen.V12.Things.WriteAnswer p0 p1 ->
            Evergreen.V13.Things.WriteAnswer p0 p1

        Evergreen.V12.Things.EditAnswer p0 ->
            Evergreen.V13.Things.EditAnswer p0

        Evergreen.V12.Things.StartReading ->
            Evergreen.V13.Things.StartReading

        Evergreen.V12.Things.Award p0 p1 ->
            Evergreen.V13.Things.Award p0 p1

        Evergreen.V12.Things.NextPrompt ->
            Evergreen.V13.Things.NextPrompt

        Evergreen.V12.Things.AdjustPoints p0 p1 ->
            Evergreen.V13.Things.AdjustPoints p0 p1

        Evergreen.V12.Things.Finish ->
            Evergreen.V13.Things.Finish


migrate_Things_Game : Evergreen.V12.Things.Game -> Evergreen.V13.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Stage : Evergreen.V12.Things.Stage -> Evergreen.V13.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V12.Things.Choosing p0 ->
            Evergreen.V13.Things.Choosing p0

        Evergreen.V12.Things.Writing p0 ->
            Evergreen.V13.Things.Writing p0

        Evergreen.V12.Things.Reading p0 ->
            Evergreen.V13.Things.Reading p0

        Evergreen.V12.Things.Over ->
            Evergreen.V13.Things.Over


migrate_Things_State : Evergreen.V12.Things.State -> Evergreen.V13.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = old.log
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_BackendMsg : Evergreen.V12.Types.BackendMsg -> Evergreen.V13.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V12.Types.Connected p0 p1 ->
            Evergreen.V13.Types.Connected p0 p1

        Evergreen.V12.Types.Disconnected p0 p1 ->
            Evergreen.V13.Types.Disconnected p0 p1

        Evergreen.V12.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V13.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V12.Types.CheckedClocks p0 ->
            Evergreen.V13.Types.CheckedClocks p0


migrate_Types_FrontendMsg : Evergreen.V12.Types.FrontendMsg -> Evergreen.V13.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V12.Types.UrlClicked p0 ->
            Evergreen.V13.Types.UrlClicked p0

        Evergreen.V12.Types.UrlChanged p0 ->
            Evergreen.V13.Types.UrlChanged p0

        Evergreen.V12.Types.Started p0 ->
            Evergreen.V13.Types.Started p0

        Evergreen.V12.Types.Ticked p0 ->
            Evergreen.V13.Types.Ticked p0

        Evergreen.V12.Types.Received p0 p1 ->
            Evergreen.V13.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V12.Types.PressedCreateRoom ->
            Evergreen.V13.Types.PressedCreateRoom

        Evergreen.V12.Types.TypedCode p0 ->
            Evergreen.V13.Types.TypedCode p0

        Evergreen.V12.Types.PressedOpenCode ->
            Evergreen.V13.Types.PressedOpenCode

        Evergreen.V12.Types.TypedName p0 ->
            Evergreen.V13.Types.TypedName p0

        Evergreen.V12.Types.PickedCreature p0 ->
            Evergreen.V13.Types.PickedCreature p0

        Evergreen.V12.Types.ShowedOff p0 ->
            Evergreen.V13.Types.ShowedOff p0

        Evergreen.V12.Types.PressedJoin ->
            Evergreen.V13.Types.PressedJoin

        Evergreen.V12.Types.PressedWatch ->
            Evergreen.V13.Types.PressedWatch

        Evergreen.V12.Types.PressedAddPerson ->
            Evergreen.V13.Types.PressedAddPerson

        Evergreen.V12.Types.PressedCancelAdd ->
            Evergreen.V13.Types.PressedCancelAdd

        Evergreen.V12.Types.TypedWord p0 p1 p2 ->
            Evergreen.V13.Types.TypedWord p0 p1 p2

        Evergreen.V12.Types.TypedPrompt p0 ->
            Evergreen.V13.Types.TypedPrompt p0

        Evergreen.V12.Types.TypedAnswer p0 p1 ->
            Evergreen.V13.Types.TypedAnswer p0 p1

        Evergreen.V12.Types.PressedAnswer p0 ->
            Evergreen.V13.Types.PressedAnswer p0

        Evergreen.V12.Types.PressedAnswerCard p0 ->
            Evergreen.V13.Types.PressedAnswerCard p0

        Evergreen.V12.Types.PressedShare p0 ->
            Evergreen.V13.Types.PressedShare p0

        Evergreen.V12.Types.PressedMute ->
            Evergreen.V13.Types.PressedMute

        Evergreen.V12.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V13.Types.PressedRenameTeam p0 p1

        Evergreen.V12.Types.TypedTeamName p0 ->
            Evergreen.V13.Types.TypedTeamName p0

        Evergreen.V12.Types.PressedSaveTeamName ->
            Evergreen.V13.Types.PressedSaveTeamName

        Evergreen.V12.Types.PressedHost ->
            Evergreen.V13.Types.PressedHost

        Evergreen.V12.Types.PickedHostTab p0 ->
            Evergreen.V13.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V12.Types.PressedPerson p0 ->
            Evergreen.V13.Types.PressedPerson p0

        Evergreen.V12.Types.Asked p0 ->
            Evergreen.V13.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V12.Types.Did p0 ->
            Evergreen.V13.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V12.Types.ChangedMind ->
            Evergreen.V13.Types.ChangedMind

        Evergreen.V12.Types.PressedSkipTitles ->
            Evergreen.V13.Types.PressedSkipTitles

        Evergreen.V12.Types.PressedSkipRecap ->
            Evergreen.V13.Types.PressedSkipRecap

        Evergreen.V12.Types.GrabbedDepth p0 ->
            Evergreen.V13.Types.GrabbedDepth p0

        Evergreen.V12.Types.DraggedDepth p0 ->
            Evergreen.V13.Types.DraggedDepth p0

        Evergreen.V12.Types.LetGoOfDepth ->
            Evergreen.V13.Types.LetGoOfDepth

        Evergreen.V12.Types.NudgedDepth p0 ->
            Evergreen.V13.Types.NudgedDepth p0

        Evergreen.V12.Types.PointedFlashlight p0 ->
            Evergreen.V13.Types.PointedFlashlight p0

        Evergreen.V12.Types.KeepsStill p0 ->
            Evergreen.V13.Types.KeepsStill p0


migrate_Types_HostTab : Evergreen.V12.Types.HostTab -> Evergreen.V13.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V12.Types.NowTab ->
            Evergreen.V13.Types.NowTab

        Evergreen.V12.Types.PeopleTab ->
            Evergreen.V13.Types.PeopleTab

        Evergreen.V12.Types.GameTab ->
            Evergreen.V13.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V12.Types.RoomStatus -> Evergreen.V13.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V12.Types.NoRoom ->
            Evergreen.V13.Types.NoRoom

        Evergreen.V12.Types.Opening p0 ->
            Evergreen.V13.Types.Opening p0

        Evergreen.V12.Types.Missing p0 ->
            Evergreen.V13.Types.Missing p0

        Evergreen.V12.Types.InRoom p0 ->
            Evergreen.V13.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V12.Types.MeetingRegulars p0 ->
            Evergreen.V13.Types.MeetingRegulars p0


migrate_Types_ToBackend : Evergreen.V12.Types.ToBackend -> Evergreen.V13.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V12.Types.CreateRoom ->
            Evergreen.V13.Types.CreateRoom

        Evergreen.V12.Types.OpenRoom p0 ->
            Evergreen.V13.Types.OpenRoom p0

        Evergreen.V12.Types.Do p0 p1 ->
            Evergreen.V13.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_ToFrontend : Evergreen.V12.Types.ToFrontend -> Evergreen.V13.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V12.Types.Hello ->
            Evergreen.V13.Types.Hello

        Evergreen.V12.Types.RoomIs p0 ->
            Evergreen.V13.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V12.Types.NoSuchRoom p0 ->
            Evergreen.V13.Types.NoSuchRoom p0
