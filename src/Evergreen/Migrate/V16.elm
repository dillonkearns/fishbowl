module Evergreen.Migrate.V16 exposing (..)

{-| There is a crown for whoever last won a game of Things, and a page at /moments,
which only exists in the browser. A TV or laptop can be the shared screen, and none is
until somebody says so. Rooms carry on where they were, in the middle of
any game, and can still undo.

Nobody has the crown at first. Rooms count the games each person has won, but not
which game they won last, or whether it was Things. A game of Things being played
now, or on its last screen, still gives the crown to whoever wins it.

Version 15 changed no types, so this goes straight from version 14.

-}

import Dict
import Evergreen.V14.Awards
import Evergreen.V14.Deep
import Evergreen.V14.DeepView
import Evergreen.V14.Depths
import Evergreen.V14.Game
import Evergreen.V14.Hats
import Evergreen.V14.Recap
import Evergreen.V14.Rides
import Evergreen.V14.RoomView
import Evergreen.V14.TeamColor
import Evergreen.V14.Things
import Evergreen.V14.ThingsView
import Evergreen.V14.Types
import Evergreen.V16.Awards
import Evergreen.V16.Deep
import Evergreen.V16.DeepView
import Evergreen.V16.Depths
import Evergreen.V16.Game
import Evergreen.V16.Hats
import Evergreen.V16.Recap
import Evergreen.V16.Rides
import Evergreen.V16.RoomView
import Evergreen.V16.TeamColor
import Evergreen.V16.Things
import Evergreen.V16.ThingsView
import Evergreen.V16.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe


frontendModel : Evergreen.V14.Types.FrontendModel -> ModelMigration Evergreen.V16.Types.FrontendModel Evergreen.V16.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V14.Types.BackendModel -> ModelMigration Evergreen.V16.Types.BackendModel Evergreen.V16.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V14.Types.FrontendMsg -> MsgMigration Evergreen.V16.Types.FrontendMsg Evergreen.V16.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V14.Types.ToBackend -> MsgMigration Evergreen.V16.Types.ToBackend Evergreen.V16.Types.BackendMsg
toBackend old =
    MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V14.Types.BackendMsg -> MsgMigration Evergreen.V16.Types.BackendMsg Evergreen.V16.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V14.Types.ToFrontend -> MsgMigration Evergreen.V16.Types.ToFrontend Evergreen.V16.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_ToBackend : Evergreen.V14.Types.ToBackend -> Evergreen.V16.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V14.Types.CreateRoom ->
            Evergreen.V16.Types.CreateRoom

        Evergreen.V14.Types.OpenRoom p0 ->
            Evergreen.V16.Types.OpenRoom p0

        Evergreen.V14.Types.Do p0 p1 ->
            Evergreen.V16.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_BackendMsg : Evergreen.V14.Types.BackendMsg -> Evergreen.V16.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V14.Types.Connected p0 p1 ->
            Evergreen.V16.Types.Connected p0 p1

        Evergreen.V14.Types.Disconnected p0 p1 ->
            Evergreen.V16.Types.Disconnected p0 p1

        Evergreen.V14.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V16.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V14.Types.CheckedClocks p0 ->
            Evergreen.V16.Types.CheckedClocks p0


migrate_Types_BackendModel : Evergreen.V14.Types.BackendModel -> Evergreen.V16.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones |> Dict.map (\_ phone -> { session = phone.session, room = phone.room, screen = False })
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V14.Types.FrontendModel -> Evergreen.V16.Types.FrontendModel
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
    , showHere = False
    , drafts = old.drafts
    , answerDrafts = old.answerDrafts
    , promptDraft = old.promptDraft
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


migrate_Awards_Award : Evergreen.V14.Awards.Award -> Evergreen.V16.Awards.Award
migrate_Awards_Award old =
    { player = old.player
    , title = old.title |> migrate_Awards_Title
    , count = old.count
    , other = old.other
    , word = old.word
    }


migrate_Awards_Title : Evergreen.V14.Awards.Title -> Evergreen.V16.Awards.Title
migrate_Awards_Title old =
    case old of
        Evergreen.V14.Awards.EvilGenius ->
            Evergreen.V16.Awards.EvilGenius

        Evergreen.V14.Awards.SlowBurn ->
            Evergreen.V16.Awards.SlowBurn

        Evergreen.V14.Awards.BuzzerBeater ->
            Evergreen.V16.Awards.BuzzerBeater

        Evergreen.V14.Awards.PickyEater ->
            Evergreen.V16.Awards.PickyEater

        Evergreen.V14.Awards.OnARoll ->
            Evergreen.V16.Awards.OnARoll

        Evergreen.V14.Awards.TheCloser ->
            Evergreen.V16.Awards.TheCloser

        Evergreen.V14.Awards.QuickCatch ->
            Evergreen.V16.Awards.QuickCatch

        Evergreen.V14.Awards.FastestFins ->
            Evergreen.V16.Awards.FastestFins

        Evergreen.V14.Awards.MindReader ->
            Evergreen.V16.Awards.MindReader

        Evergreen.V14.Awards.SoftTouch ->
            Evergreen.V16.Awards.SoftTouch

        Evergreen.V14.Awards.LikeClockwork ->
            Evergreen.V16.Awards.LikeClockwork

        Evergreen.V14.Awards.CleanPlate ->
            Evergreen.V16.Awards.CleanPlate

        Evergreen.V14.Awards.MostlyHarmless ->
            Evergreen.V16.Awards.MostlyHarmless

        Evergreen.V14.Awards.SecretWeapon ->
            Evergreen.V16.Awards.SecretWeapon

        Evergreen.V14.Awards.Daredevil ->
            Evergreen.V16.Awards.Daredevil

        Evergreen.V14.Awards.WorthAShot ->
            Evergreen.V16.Awards.WorthAShot

        Evergreen.V14.Awards.PokerFace ->
            Evergreen.V16.Awards.PokerFace

        Evergreen.V14.Awards.Ghost ->
            Evergreen.V16.Awards.Ghost

        Evergreen.V14.Awards.KnowsTooMuch ->
            Evergreen.V16.Awards.KnowsTooMuch

        Evergreen.V14.Awards.OpenBook ->
            Evergreen.V16.Awards.OpenBook

        Evergreen.V14.Awards.HouseholdName ->
            Evergreen.V16.Awards.HouseholdName

        Evergreen.V14.Awards.QuickDraw ->
            Evergreen.V16.Awards.QuickDraw

        Evergreen.V14.Awards.WideNet ->
            Evergreen.V16.Awards.WideNet

        Evergreen.V14.Awards.Bloodhound ->
            Evergreen.V16.Awards.Bloodhound

        Evergreen.V14.Awards.FashionablyLate ->
            Evergreen.V16.Awards.FashionablyLate

        Evergreen.V14.Awards.HereComesTheJudge ->
            Evergreen.V16.Awards.HereComesTheJudge

        Evergreen.V14.Awards.HereForTheSnacks ->
            Evergreen.V16.Awards.HereForTheSnacks

        Evergreen.V14.Awards.Lighthouse ->
            Evergreen.V16.Awards.Lighthouse

        Evergreen.V14.Awards.SpotOn ->
            Evergreen.V16.Awards.SpotOn

        Evergreen.V14.Awards.HomingPigeon ->
            Evergreen.V16.Awards.HomingPigeon

        Evergreen.V14.Awards.TreasureMap ->
            Evergreen.V16.Awards.TreasureMap

        Evergreen.V14.Awards.Cannonball ->
            Evergreen.V16.Awards.Cannonball

        Evergreen.V14.Awards.DeepThinker ->
            Evergreen.V16.Awards.DeepThinker

        Evergreen.V14.Awards.DeepEnd ->
            Evergreen.V16.Awards.DeepEnd

        Evergreen.V14.Awards.ShallowEnd ->
            Evergreen.V16.Awards.ShallowEnd

        Evergreen.V14.Awards.ColdFeet ->
            Evergreen.V16.Awards.ColdFeet

        Evergreen.V14.Awards.ShowPony ->
            Evergreen.V16.Awards.ShowPony

        Evergreen.V14.Awards.NoDrama ->
            Evergreen.V16.Awards.NoDrama


migrate_DeepView_DeepView : Evergreen.V14.DeepView.DeepView -> Evergreen.V16.DeepView.DeepView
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


migrate_DeepView_Moment : Evergreen.V14.DeepView.Moment -> Evergreen.V16.DeepView.Moment
migrate_DeepView_Moment old =
    case old of
        Evergreen.V14.DeepView.NextUp ->
            Evergreen.V16.DeepView.NextUp

        Evergreen.V14.DeepView.Choosing p0 ->
            Evergreen.V16.DeepView.Choosing p0

        Evergreen.V14.DeepView.Lighting p0 ->
            Evergreen.V16.DeepView.Lighting p0

        Evergreen.V14.DeepView.Revealed ->
            Evergreen.V16.DeepView.Revealed

        Evergreen.V14.DeepView.GameOver ->
            Evergreen.V16.DeepView.GameOver


migrate_Deep_Action : Evergreen.V14.Deep.Action -> Evergreen.V16.Deep.Action
migrate_Deep_Action old =
    case old of
        Evergreen.V14.Deep.ClaimHiding ->
            Evergreen.V16.Deep.ClaimHiding

        Evergreen.V14.Deep.ReleaseHiding ->
            Evergreen.V16.Deep.ReleaseHiding

        Evergreen.V14.Deep.PickHider p0 ->
            Evergreen.V16.Deep.PickHider p0

        Evergreen.V14.Deep.SetHider p0 ->
            Evergreen.V16.Deep.SetHider p0

        Evergreen.V14.Deep.OtherWords ->
            Evergreen.V16.Deep.OtherWords

        Evergreen.V14.Deep.SaidIt ->
            Evergreen.V16.Deep.SaidIt

        Evergreen.V14.Deep.PutAway ->
            Evergreen.V16.Deep.PutAway

        Evergreen.V14.Deep.Aim p0 ->
            Evergreen.V16.Deep.Aim p0

        Evergreen.V14.Deep.Dive p0 ->
            Evergreen.V16.Deep.Dive p0

        Evergreen.V14.Deep.Shine p0 ->
            Evergreen.V16.Deep.Shine p0

        Evergreen.V14.Deep.NextClue ->
            Evergreen.V16.Deep.NextClue

        Evergreen.V14.Deep.SkipClue ->
            Evergreen.V16.Deep.SkipClue

        Evergreen.V14.Deep.DiveAgain ->
            Evergreen.V16.Deep.DiveAgain

        Evergreen.V14.Deep.AdjustPoints p0 p1 ->
            Evergreen.V16.Deep.AdjustPoints p0 p1

        Evergreen.V14.Deep.Finish ->
            Evergreen.V16.Deep.Finish


migrate_Deep_Game : Evergreen.V14.Deep.Game -> Evergreen.V16.Deep.Game
migrate_Deep_Game old =
    { state = old.state |> migrate_Deep_State
    , history = old.history |> List.map migrate_Deep_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Deep_Stage : Evergreen.V14.Deep.Stage -> Evergreen.V16.Deep.Stage
migrate_Deep_Stage old =
    case old of
        Evergreen.V14.Deep.Hiding ->
            Evergreen.V16.Deep.Hiding

        Evergreen.V14.Deep.Diving p0 ->
            Evergreen.V16.Deep.Diving p0

        Evergreen.V14.Deep.Pointing p0 ->
            Evergreen.V16.Deep.Pointing p0

        Evergreen.V14.Deep.Found ->
            Evergreen.V16.Deep.Found

        Evergreen.V14.Deep.Over ->
            Evergreen.V16.Deep.Over


migrate_Deep_State : Evergreen.V14.Deep.State -> Evergreen.V16.Deep.State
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


migrate_Depths_Pair : Evergreen.V14.Depths.Pair -> Evergreen.V16.Depths.Pair
migrate_Depths_Pair old =
    old


migrate_Game_Action : Evergreen.V14.Game.Action -> Evergreen.V16.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V14.Game.ChooseMode p0 ->
            Evergreen.V16.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V14.Game.SwitchTo p0 ->
            Evergreen.V16.Game.SwitchTo (p0 |> migrate_Game_Mode)

        Evergreen.V14.Game.InThings p0 ->
            Evergreen.V16.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V14.Game.InDeep p0 ->
            Evergreen.V16.Game.InDeep (p0 |> migrate_Deep_Action)

        Evergreen.V14.Game.SetFirstTo p0 ->
            Evergreen.V16.Game.SetFirstTo p0

        Evergreen.V14.Game.Join p0 p1 ->
            Evergreen.V16.Game.Join p0 p1

        Evergreen.V14.Game.Rename p0 p1 ->
            Evergreen.V16.Game.Rename p0 p1

        Evergreen.V14.Game.SetEmblem p0 p1 ->
            Evergreen.V16.Game.SetEmblem p0 p1

        Evergreen.V14.Game.SetWord p0 p1 p2 ->
            Evergreen.V16.Game.SetWord p0 p1 p2

        Evergreen.V14.Game.Finalize p0 ->
            Evergreen.V16.Game.Finalize p0

        Evergreen.V14.Game.Unfinalize p0 ->
            Evergreen.V16.Game.Unfinalize p0

        Evergreen.V14.Game.RemovePlayer p0 ->
            Evergreen.V16.Game.RemovePlayer p0

        Evergreen.V14.Game.CarryOnAs p0 ->
            Evergreen.V16.Game.CarryOnAs p0

        Evergreen.V14.Game.MovePlayer p0 p1 ->
            Evergreen.V16.Game.MovePlayer p0 p1

        Evergreen.V14.Game.ShuffleTeams ->
            Evergreen.V16.Game.ShuffleTeams

        Evergreen.V14.Game.SetTeamCount p0 ->
            Evergreen.V16.Game.SetTeamCount p0

        Evergreen.V14.Game.RenameTeam p0 p1 ->
            Evergreen.V16.Game.RenameTeam p0 p1

        Evergreen.V14.Game.LetTeamBehindStart p0 ->
            Evergreen.V16.Game.LetTeamBehindStart p0

        Evergreen.V14.Game.ShowOff p0 ->
            Evergreen.V16.Game.ShowOff p0

        Evergreen.V14.Game.StealHat p0 p1 ->
            Evergreen.V16.Game.StealHat p0 p1

        Evergreen.V14.Game.PickRide p0 p1 ->
            Evergreen.V16.Game.PickRide p0 (p1 |> migrate_Rides_Ride)

        Evergreen.V14.Game.PickColor p0 p1 ->
            Evergreen.V16.Game.PickColor p0 (p1 |> migrate_TeamColor_TeamColor)

        Evergreen.V14.Game.SetWordsPerPlayer p0 ->
            Evergreen.V16.Game.SetWordsPerPlayer p0

        Evergreen.V14.Game.StartGame ->
            Evergreen.V16.Game.StartGame

        Evergreen.V14.Game.ClaimClues ->
            Evergreen.V16.Game.ClaimClues

        Evergreen.V14.Game.PickClueGiver p0 ->
            Evergreen.V16.Game.PickClueGiver p0

        Evergreen.V14.Game.ReleaseClues ->
            Evergreen.V16.Game.ReleaseClues

        Evergreen.V14.Game.StartClock ->
            Evergreen.V16.Game.StartClock

        Evergreen.V14.Game.OfferDare p0 p1 ->
            Evergreen.V16.Game.OfferDare p0 p1

        Evergreen.V14.Game.WithdrawDare ->
            Evergreen.V16.Game.WithdrawDare

        Evergreen.V14.Game.TakeDare ->
            Evergreen.V16.Game.TakeDare

        Evergreen.V14.Game.JudgeDare p0 ->
            Evergreen.V16.Game.JudgeDare p0

        Evergreen.V14.Game.Guessed p0 ->
            Evergreen.V16.Game.Guessed p0

        Evergreen.V14.Game.Skip p0 ->
            Evergreen.V16.Game.Skip p0

        Evergreen.V14.Game.UndoGuess ->
            Evergreen.V16.Game.UndoGuess

        Evergreen.V14.Game.Pause ->
            Evergreen.V16.Game.Pause

        Evergreen.V14.Game.Resume ->
            Evergreen.V16.Game.Resume

        Evergreen.V14.Game.AdjustTime p0 ->
            Evergreen.V16.Game.AdjustTime p0

        Evergreen.V14.Game.EndTurn ->
            Evergreen.V16.Game.EndTurn

        Evergreen.V14.Game.ReopenTurn ->
            Evergreen.V16.Game.ReopenTurn

        Evergreen.V14.Game.CountInPlay ->
            Evergreen.V16.Game.CountInPlay

        Evergreen.V14.Game.TakeBack p0 ->
            Evergreen.V16.Game.TakeBack p0

        Evergreen.V14.Game.SetUpTeam p0 ->
            Evergreen.V16.Game.SetUpTeam p0

        Evergreen.V14.Game.AdjustScore p0 p1 ->
            Evergreen.V16.Game.AdjustScore p0 p1

        Evergreen.V14.Game.NextRound ->
            Evergreen.V16.Game.NextRound

        Evergreen.V14.Game.RestartRound ->
            Evergreen.V16.Game.RestartRound

        Evergreen.V14.Game.Undo ->
            Evergreen.V16.Game.Undo

        Evergreen.V14.Game.BackToLobby ->
            Evergreen.V16.Game.BackToLobby

        Evergreen.V14.Game.PlayAgain ->
            Evergreen.V16.Game.PlayAgain

        Evergreen.V14.Game.MakeHost p0 ->
            Evergreen.V16.Game.MakeHost p0

        Evergreen.V14.Game.BecomeHost ->
            Evergreen.V16.Game.BecomeHost


migrate_Game_Clock : Evergreen.V14.Game.Clock -> Evergreen.V16.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V14.Game.Running p0 ->
            Evergreen.V16.Game.Running p0

        Evergreen.V14.Game.Paused p0 ->
            Evergreen.V16.Game.Paused p0


migrate_Game_Game : Evergreen.V14.Game.Game -> Evergreen.V16.Game.Game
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


migrate_Game_Job : Evergreen.V14.Game.Job -> Evergreen.V16.Game.Job
migrate_Game_Job old =
    case old of
        Evergreen.V14.Game.PicksRide ->
            Evergreen.V16.Game.PicksRide

        Evergreen.V14.Game.PicksColor ->
            Evergreen.V16.Game.PicksColor

        Evergreen.V14.Game.PicksName ->
            Evergreen.V16.Game.PicksName


migrate_Game_LastTurn : Evergreen.V14.Game.LastTurn -> Evergreen.V16.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V14.Game.Mode -> Evergreen.V16.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V14.Game.Fishbowl ->
            Evergreen.V16.Game.Fishbowl

        Evergreen.V14.Game.Things ->
            Evergreen.V16.Game.Things

        Evergreen.V14.Game.DeepDown ->
            Evergreen.V16.Game.DeepDown


migrate_Game_Phase : Evergreen.V14.Game.Phase -> Evergreen.V16.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V14.Game.Lobby ->
            Evergreen.V16.Game.Lobby

        Evergreen.V14.Game.Playing p0 ->
            Evergreen.V16.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V14.Game.PlayingThings p0 ->
            Evergreen.V16.Game.PlayingThings (p0 |> migrate_Things_Game)

        Evergreen.V14.Game.PlayingDeep p0 ->
            Evergreen.V16.Game.PlayingDeep (p0 |> migrate_Deep_Game)


migrate_Game_Player : Evergreen.V14.Game.Player -> Evergreen.V16.Game.Player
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


migrate_Game_Room : Evergreen.V14.Game.Room -> Evergreen.V16.Game.Room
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
    , crown = Nothing
    , pairsSeen = old.pairsSeen
    , firstTo = old.firstTo
    , theft = old.theft |> Maybe.map migrate_Game_Theft
    , thefts = old.thefts
    , rides = old.rides |> Dict.map (\_ -> migrate_Rides_Ride)
    , colors = old.colors |> List.map migrate_TeamColor_TeamColor
    }


migrate_Game_Stage : Evergreen.V14.Game.Stage -> Evergreen.V16.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V14.Game.Between ->
            Evergreen.V16.Game.Between

        Evergreen.V14.Game.Ready p0 ->
            Evergreen.V16.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V14.Game.Guessing p0 ->
            Evergreen.V16.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V14.Game.RoundBreak p0 ->
            Evergreen.V16.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V14.Game.LastDare ->
            Evergreen.V16.Game.LastDare

        Evergreen.V14.Game.Over ->
            Evergreen.V16.Game.Over


migrate_Game_Theft : Evergreen.V14.Game.Theft -> Evergreen.V16.Game.Theft
migrate_Game_Theft old =
    { thief = old.thief
    , victim = old.victim
    , hat = old.hat |> migrate_Hats_Hat
    }


migrate_Game_Turn : Evergreen.V14.Game.Turn -> Evergreen.V16.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_Hats_Hat : Evergreen.V14.Hats.Hat -> Evergreen.V16.Hats.Hat
migrate_Hats_Hat old =
    case old of
        Evergreen.V14.Hats.Bowler ->
            Evergreen.V16.Hats.Bowler

        Evergreen.V14.Hats.Beret ->
            Evergreen.V16.Hats.Beret

        Evergreen.V14.Hats.Stetson ->
            Evergreen.V16.Hats.Stetson

        Evergreen.V14.Hats.FlatCap ->
            Evergreen.V16.Hats.FlatCap

        Evergreen.V14.Hats.Beanie ->
            Evergreen.V16.Hats.Beanie

        Evergreen.V14.Hats.CaptainsCap ->
            Evergreen.V16.Hats.CaptainsCap

        Evergreen.V14.Hats.SantaHat ->
            Evergreen.V16.Hats.SantaHat

        Evergreen.V14.Hats.PirateHat ->
            Evergreen.V16.Hats.PirateHat


migrate_Recap_Recap : Evergreen.V14.Recap.Recap -> Evergreen.V16.Recap.Recap
migrate_Recap_Recap old =
    { why = old.why |> migrate_Recap_Why
    , was = old.was
    }


migrate_Recap_Why : Evergreen.V14.Recap.Why -> Evergreen.V16.Recap.Why
migrate_Recap_Why old =
    case old of
        Evergreen.V14.Recap.Started ->
            Evergreen.V16.Recap.Started

        Evergreen.V14.Recap.TurnEnded ->
            Evergreen.V16.Recap.TurnEnded

        Evergreen.V14.Recap.DareJudged ->
            Evergreen.V16.Recap.DareJudged


migrate_Rides_Ride : Evergreen.V14.Rides.Ride -> Evergreen.V16.Rides.Ride
migrate_Rides_Ride old =
    case old of
        Evergreen.V14.Rides.PirateShip ->
            Evergreen.V16.Rides.PirateShip

        Evergreen.V14.Rides.Submarine ->
            Evergreen.V16.Rides.Submarine

        Evergreen.V14.Rides.Canoe ->
            Evergreen.V16.Rides.Canoe

        Evergreen.V14.Rides.Bathtub ->
            Evergreen.V16.Rides.Bathtub

        Evergreen.V14.Rides.Couch ->
            Evergreen.V16.Rides.Couch

        Evergreen.V14.Rides.SantasSleigh ->
            Evergreen.V16.Rides.SantasSleigh


migrate_RoomView_Boat : Evergreen.V14.RoomView.Boat -> Evergreen.V16.RoomView.Boat
migrate_RoomView_Boat old =
    { team = old.team
    , color = old.color |> migrate_TeamColor_TeamColor
    , ride = old.ride |> Maybe.map migrate_Rides_Ride
    , captain = old.captain
    , painter = old.painter
    , namer = old.namer
    , upForGrabs = old.upForGrabs |> List.map migrate_Game_Job
    }


migrate_RoomView_GameView : Evergreen.V14.RoomView.GameView -> Evergreen.V16.RoomView.GameView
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


migrate_RoomView_LastTurnView : Evergreen.V14.RoomView.LastTurnView -> Evergreen.V16.RoomView.LastTurnView
migrate_RoomView_LastTurnView old =
    { team = old.team
    , player = old.player
    , guessed = old.guessed
    , canFix = old.canFix
    , wordInPlay = old.wordInPlay
    , sameRound = old.sameRound
    , remark = old.remark |> Maybe.map migrate_Awards_Award
    }


migrate_RoomView_Mine : Evergreen.V14.RoomView.Mine -> Evergreen.V16.RoomView.Mine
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


migrate_RoomView_Moment : Evergreen.V14.RoomView.Moment -> Evergreen.V16.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V14.RoomView.BetweenTurns ->
            Evergreen.V16.RoomView.BetweenTurns

        Evergreen.V14.RoomView.GettingReady p0 ->
            Evergreen.V16.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V14.RoomView.Guessing p0 ->
            Evergreen.V16.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V14.RoomView.BetweenRounds p0 ->
            Evergreen.V16.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V14.RoomView.SettlingTheLastDare ->
            Evergreen.V16.RoomView.SettlingTheLastDare

        Evergreen.V14.RoomView.GameOver ->
            Evergreen.V16.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V14.RoomView.Person -> Evergreen.V16.RoomView.Person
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


migrate_RoomView_RoomView : Evergreen.V14.RoomView.RoomView -> Evergreen.V16.RoomView.RoomView
migrate_RoomView_RoomView old =
    { code = old.code
    , mode = old.mode |> migrate_Game_Mode
    , serverNow = old.serverNow
    , isHost = old.isHost
    , hostHere = old.hostHere
    , sharedScreen = False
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
    , crowning = Nothing
    , game = old.game |> Maybe.map migrate_RoomView_GameView
    , things = old.things |> Maybe.map migrate_ThingsView_ThingsView
    , deep = old.deep |> Maybe.map migrate_DeepView_DeepView
    , firstTo = old.firstTo
    }


migrate_RoomView_TurnView : Evergreen.V14.RoomView.TurnView -> Evergreen.V16.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_TeamColor_TeamColor : Evergreen.V14.TeamColor.TeamColor -> Evergreen.V16.TeamColor.TeamColor
migrate_TeamColor_TeamColor old =
    case old of
        Evergreen.V14.TeamColor.Coral ->
            Evergreen.V16.TeamColor.Coral

        Evergreen.V14.TeamColor.Lagoon ->
            Evergreen.V16.TeamColor.Lagoon

        Evergreen.V14.TeamColor.Kelp ->
            Evergreen.V16.TeamColor.Kelp

        Evergreen.V14.TeamColor.Moonlight ->
            Evergreen.V16.TeamColor.Moonlight

        Evergreen.V14.TeamColor.Flamingo ->
            Evergreen.V16.TeamColor.Flamingo

        Evergreen.V14.TeamColor.Tangerine ->
            Evergreen.V16.TeamColor.Tangerine


migrate_ThingsView_Moment : Evergreen.V14.ThingsView.Moment -> Evergreen.V16.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V14.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V16.ThingsView.ChoosingPrompt p0

        Evergreen.V14.ThingsView.WritingAnswers p0 ->
            Evergreen.V16.ThingsView.WritingAnswers p0

        Evergreen.V14.ThingsView.ReadingAnswers p0 ->
            Evergreen.V16.ThingsView.ReadingAnswers (p0 |> migrate_ThingsView_Round)

        Evergreen.V14.ThingsView.GameOver ->
            Evergreen.V16.ThingsView.GameOver


migrate_ThingsView_Round : Evergreen.V14.ThingsView.Round -> Evergreen.V16.ThingsView.Round
migrate_ThingsView_Round old =
    { prompt = old.prompt
    , answers = old.answers
    , revealed = old.revealed
    , turn = old.turn
    , next = old.next
    , stillIn = old.stillIn
    , haul = old.haul
    , bonus = old.bonus
    , slip = old.slip |> Maybe.map migrate_ThingsView_Slip
    , takeBack = old.takeBack |> Maybe.map migrate_Things_LastTurn
    }


migrate_ThingsView_Slip : Evergreen.V14.ThingsView.Slip -> Evergreen.V16.ThingsView.Slip
migrate_ThingsView_Slip old =
    case old of
        Evergreen.V14.ThingsView.TheirOwn ->
            Evergreen.V16.ThingsView.TheirOwn

        Evergreen.V14.ThingsView.TheJudges ->
            Evergreen.V16.ThingsView.TheJudges


migrate_ThingsView_ThingsView : Evergreen.V14.ThingsView.ThingsView -> Evergreen.V16.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , undoLosesAnswers = old.undoLosesAnswers
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V14.Things.Action -> Evergreen.V16.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V14.Things.ClaimJudge ->
            Evergreen.V16.Things.ClaimJudge

        Evergreen.V14.Things.ReleaseJudge ->
            Evergreen.V16.Things.ReleaseJudge

        Evergreen.V14.Things.SetJudge p0 ->
            Evergreen.V16.Things.SetJudge p0

        Evergreen.V14.Things.PickPrompt p0 ->
            Evergreen.V16.Things.PickPrompt p0

        Evergreen.V14.Things.OtherPrompts ->
            Evergreen.V16.Things.OtherPrompts

        Evergreen.V14.Things.ChangePrompt ->
            Evergreen.V16.Things.ChangePrompt

        Evergreen.V14.Things.UndoPrompt ->
            Evergreen.V16.Things.UndoPrompt

        Evergreen.V14.Things.WriteAnswer p0 p1 ->
            Evergreen.V16.Things.WriteAnswer p0 p1

        Evergreen.V14.Things.EditAnswer p0 ->
            Evergreen.V16.Things.EditAnswer p0

        Evergreen.V14.Things.StartReading ->
            Evergreen.V16.Things.StartReading

        Evergreen.V14.Things.GuessedRight p0 p1 ->
            Evergreen.V16.Things.GuessedRight p0 p1

        Evergreen.V14.Things.GuessedWrong p0 ->
            Evergreen.V16.Things.GuessedWrong p0

        Evergreen.V14.Things.SetTurn p0 ->
            Evergreen.V16.Things.SetTurn p0

        Evergreen.V14.Things.UndoTurn ->
            Evergreen.V16.Things.UndoTurn

        Evergreen.V14.Things.NextPrompt ->
            Evergreen.V16.Things.NextPrompt

        Evergreen.V14.Things.AdjustPoints p0 p1 ->
            Evergreen.V16.Things.AdjustPoints p0 p1

        Evergreen.V14.Things.Finish ->
            Evergreen.V16.Things.Finish


migrate_Things_Game : Evergreen.V14.Things.Game -> Evergreen.V16.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_LastTurn : Evergreen.V14.Things.LastTurn -> Evergreen.V16.Things.LastTurn
migrate_Things_LastTurn old =
    case old of
        Evergreen.V14.Things.PointOf p0 ->
            Evergreen.V16.Things.PointOf p0

        Evergreen.V14.Things.TurnOf p0 ->
            Evergreen.V16.Things.TurnOf p0


migrate_Things_Stage : Evergreen.V14.Things.Stage -> Evergreen.V16.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V14.Things.Choosing p0 ->
            Evergreen.V16.Things.Choosing p0

        Evergreen.V14.Things.Writing p0 ->
            Evergreen.V16.Things.Writing p0

        Evergreen.V14.Things.Reading p0 ->
            Evergreen.V16.Things.Reading p0

        Evergreen.V14.Things.Over ->
            Evergreen.V16.Things.Over


migrate_Things_State : Evergreen.V14.Things.State -> Evergreen.V16.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = old.log
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_FrontendMsg : Evergreen.V14.Types.FrontendMsg -> Evergreen.V16.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V14.Types.UrlClicked p0 ->
            Evergreen.V16.Types.UrlClicked p0

        Evergreen.V14.Types.UrlChanged p0 ->
            Evergreen.V16.Types.UrlChanged p0

        Evergreen.V14.Types.Started p0 ->
            Evergreen.V16.Types.Started p0

        Evergreen.V14.Types.Ticked p0 ->
            Evergreen.V16.Types.Ticked p0

        Evergreen.V14.Types.Received p0 p1 ->
            Evergreen.V16.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V14.Types.PressedCreateRoom ->
            Evergreen.V16.Types.PressedCreateRoom

        Evergreen.V14.Types.TypedCode p0 ->
            Evergreen.V16.Types.TypedCode p0

        Evergreen.V14.Types.PressedOpenCode ->
            Evergreen.V16.Types.PressedOpenCode

        Evergreen.V14.Types.TypedName p0 ->
            Evergreen.V16.Types.TypedName p0

        Evergreen.V14.Types.PickedCreature p0 ->
            Evergreen.V16.Types.PickedCreature p0

        Evergreen.V14.Types.ShowedOff p0 ->
            Evergreen.V16.Types.ShowedOff p0

        Evergreen.V14.Types.PressedJoin ->
            Evergreen.V16.Types.PressedJoin

        Evergreen.V14.Types.PressedWatch ->
            Evergreen.V16.Types.PressedWatch

        Evergreen.V14.Types.PressedAddPerson ->
            Evergreen.V16.Types.PressedAddPerson

        Evergreen.V14.Types.PressedCancelAdd ->
            Evergreen.V16.Types.PressedCancelAdd

        Evergreen.V14.Types.TypedWord p0 p1 p2 ->
            Evergreen.V16.Types.TypedWord p0 p1 p2

        Evergreen.V14.Types.TypedPrompt p0 ->
            Evergreen.V16.Types.TypedPrompt p0

        Evergreen.V14.Types.TypedAnswer p0 p1 ->
            Evergreen.V16.Types.TypedAnswer p0 p1

        Evergreen.V14.Types.PressedAnswer p0 ->
            Evergreen.V16.Types.PressedAnswer p0

        Evergreen.V14.Types.PressedShare p0 ->
            Evergreen.V16.Types.PressedShare p0

        Evergreen.V14.Types.PressedMute ->
            Evergreen.V16.Types.PressedMute

        Evergreen.V14.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V16.Types.PressedRenameTeam p0 p1

        Evergreen.V14.Types.TypedTeamName p0 ->
            Evergreen.V16.Types.TypedTeamName p0

        Evergreen.V14.Types.PressedSaveTeamName ->
            Evergreen.V16.Types.PressedSaveTeamName

        Evergreen.V14.Types.PressedHost ->
            Evergreen.V16.Types.PressedHost

        Evergreen.V14.Types.PickedHostTab p0 ->
            Evergreen.V16.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V14.Types.PressedPerson p0 ->
            Evergreen.V16.Types.PressedPerson p0

        Evergreen.V14.Types.Asked p0 ->
            Evergreen.V16.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V14.Types.Did p0 ->
            Evergreen.V16.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V14.Types.ChangedMind ->
            Evergreen.V16.Types.ChangedMind

        Evergreen.V14.Types.PressedSkipTitles ->
            Evergreen.V16.Types.PressedSkipTitles

        Evergreen.V14.Types.PressedSkipRecap ->
            Evergreen.V16.Types.PressedSkipRecap

        Evergreen.V14.Types.GrabbedDepth p0 ->
            Evergreen.V16.Types.GrabbedDepth p0

        Evergreen.V14.Types.DraggedDepth p0 ->
            Evergreen.V16.Types.DraggedDepth p0

        Evergreen.V14.Types.LetGoOfDepth ->
            Evergreen.V16.Types.LetGoOfDepth

        Evergreen.V14.Types.NudgedDepth p0 ->
            Evergreen.V16.Types.NudgedDepth p0

        Evergreen.V14.Types.PointedFlashlight p0 ->
            Evergreen.V16.Types.PointedFlashlight p0

        Evergreen.V14.Types.KeepsStill p0 ->
            Evergreen.V16.Types.KeepsStill p0


migrate_Types_HostTab : Evergreen.V14.Types.HostTab -> Evergreen.V16.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V14.Types.NowTab ->
            Evergreen.V16.Types.NowTab

        Evergreen.V14.Types.PeopleTab ->
            Evergreen.V16.Types.PeopleTab

        Evergreen.V14.Types.GameTab ->
            Evergreen.V16.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V14.Types.RoomStatus -> Evergreen.V16.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V14.Types.NoRoom ->
            Evergreen.V16.Types.NoRoom

        Evergreen.V14.Types.Opening p0 ->
            Evergreen.V16.Types.Opening p0

        Evergreen.V14.Types.Missing p0 ->
            Evergreen.V16.Types.Missing p0

        Evergreen.V14.Types.InRoom p0 ->
            Evergreen.V16.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V14.Types.MeetingRegulars p0 ->
            Evergreen.V16.Types.MeetingRegulars p0


migrate_Types_ToFrontend : Evergreen.V14.Types.ToFrontend -> Evergreen.V16.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V14.Types.Hello ->
            Evergreen.V16.Types.Hello

        Evergreen.V14.Types.RoomIs p0 ->
            Evergreen.V16.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V14.Types.NoSuchRoom p0 ->
            Evergreen.V16.Types.NoSuchRoom p0
