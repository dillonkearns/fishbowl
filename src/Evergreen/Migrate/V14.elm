module Evergreen.Migrate.V14 exposing (..)

{-| Somebody can carry on as themselves on another phone, and undo asks before it
throws answers away. Rooms carry on where they were.

The list of connected phones starts empty. It could hold phones that had left, and
one of those could stop anybody taking over as host. Every phone connects again
after a deploy, which puts it back.

Answers read out before now were never kept in the log, so they have no words to
quote in the titles.

People take turns guessing in Things now, and a round that was being read out
never said whose turn it was. A room in the middle of one goes back to the lobby,
with its people and the games they have won. Any other game of Things carries on,
but can't be undone past the deploy.

-}

import Dict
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
import Lamdera.Migrations exposing (..)
import List
import Maybe


frontendModel : Evergreen.V13.Types.FrontendModel -> ModelMigration Evergreen.V14.Types.FrontendModel Evergreen.V14.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V13.Types.BackendModel -> ModelMigration Evergreen.V14.Types.BackendModel Evergreen.V14.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V13.Types.FrontendMsg -> MsgMigration Evergreen.V14.Types.FrontendMsg Evergreen.V14.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V13.Types.ToBackend -> MsgMigration Evergreen.V14.Types.ToBackend Evergreen.V14.Types.BackendMsg
toBackend old =
    MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V13.Types.BackendMsg -> MsgMigration Evergreen.V14.Types.BackendMsg Evergreen.V14.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V13.Types.ToFrontend -> MsgMigration Evergreen.V14.Types.ToFrontend Evergreen.V14.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V13.Types.BackendModel -> Evergreen.V14.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = Dict.empty
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V13.Types.FrontendModel -> Evergreen.V14.Types.FrontendModel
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


migrate_Awards_Award : Evergreen.V13.Awards.Award -> Evergreen.V14.Awards.Award
migrate_Awards_Award old =
    { player = old.player
    , title = old.title |> migrate_Awards_Title
    , count = old.count
    , other = old.other
    , word = old.word
    }


migrate_Awards_Title : Evergreen.V13.Awards.Title -> Evergreen.V14.Awards.Title
migrate_Awards_Title old =
    case old of
        Evergreen.V13.Awards.EvilGenius ->
            Evergreen.V14.Awards.EvilGenius

        Evergreen.V13.Awards.SlowBurn ->
            Evergreen.V14.Awards.SlowBurn

        Evergreen.V13.Awards.BuzzerBeater ->
            Evergreen.V14.Awards.BuzzerBeater

        Evergreen.V13.Awards.PickyEater ->
            Evergreen.V14.Awards.PickyEater

        Evergreen.V13.Awards.OnARoll ->
            Evergreen.V14.Awards.OnARoll

        Evergreen.V13.Awards.TheCloser ->
            Evergreen.V14.Awards.TheCloser

        Evergreen.V13.Awards.QuickCatch ->
            Evergreen.V14.Awards.QuickCatch

        Evergreen.V13.Awards.FastestFins ->
            Evergreen.V14.Awards.FastestFins

        Evergreen.V13.Awards.MindReader ->
            Evergreen.V14.Awards.MindReader

        Evergreen.V13.Awards.SoftTouch ->
            Evergreen.V14.Awards.SoftTouch

        Evergreen.V13.Awards.LikeClockwork ->
            Evergreen.V14.Awards.LikeClockwork

        Evergreen.V13.Awards.CleanPlate ->
            Evergreen.V14.Awards.CleanPlate

        Evergreen.V13.Awards.MostlyHarmless ->
            Evergreen.V14.Awards.MostlyHarmless

        Evergreen.V13.Awards.SecretWeapon ->
            Evergreen.V14.Awards.SecretWeapon

        Evergreen.V13.Awards.Daredevil ->
            Evergreen.V14.Awards.Daredevil

        Evergreen.V13.Awards.WorthAShot ->
            Evergreen.V14.Awards.WorthAShot

        Evergreen.V13.Awards.PokerFace ->
            Evergreen.V14.Awards.PokerFace

        Evergreen.V13.Awards.Ghost ->
            Evergreen.V14.Awards.Ghost

        Evergreen.V13.Awards.KnowsTooMuch ->
            Evergreen.V14.Awards.KnowsTooMuch

        Evergreen.V13.Awards.OpenBook ->
            Evergreen.V14.Awards.OpenBook

        Evergreen.V13.Awards.HouseholdName ->
            Evergreen.V14.Awards.HouseholdName

        Evergreen.V13.Awards.QuickDraw ->
            Evergreen.V14.Awards.QuickDraw

        Evergreen.V13.Awards.WideNet ->
            Evergreen.V14.Awards.WideNet

        Evergreen.V13.Awards.Bloodhound ->
            Evergreen.V14.Awards.Bloodhound

        Evergreen.V13.Awards.FashionablyLate ->
            Evergreen.V14.Awards.FashionablyLate

        Evergreen.V13.Awards.HereComesTheJudge ->
            Evergreen.V14.Awards.HereComesTheJudge

        Evergreen.V13.Awards.HereForTheSnacks ->
            Evergreen.V14.Awards.HereForTheSnacks

        Evergreen.V13.Awards.Lighthouse ->
            Evergreen.V14.Awards.Lighthouse

        Evergreen.V13.Awards.SpotOn ->
            Evergreen.V14.Awards.SpotOn

        Evergreen.V13.Awards.HomingPigeon ->
            Evergreen.V14.Awards.HomingPigeon

        Evergreen.V13.Awards.TreasureMap ->
            Evergreen.V14.Awards.TreasureMap

        Evergreen.V13.Awards.Cannonball ->
            Evergreen.V14.Awards.Cannonball

        Evergreen.V13.Awards.DeepThinker ->
            Evergreen.V14.Awards.DeepThinker

        Evergreen.V13.Awards.DeepEnd ->
            Evergreen.V14.Awards.DeepEnd

        Evergreen.V13.Awards.ShallowEnd ->
            Evergreen.V14.Awards.ShallowEnd

        Evergreen.V13.Awards.ColdFeet ->
            Evergreen.V14.Awards.ColdFeet

        Evergreen.V13.Awards.ShowPony ->
            Evergreen.V14.Awards.ShowPony

        Evergreen.V13.Awards.NoDrama ->
            Evergreen.V14.Awards.NoDrama


migrate_DeepView_DeepView : Evergreen.V13.DeepView.DeepView -> Evergreen.V14.DeepView.DeepView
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


migrate_DeepView_Moment : Evergreen.V13.DeepView.Moment -> Evergreen.V14.DeepView.Moment
migrate_DeepView_Moment old =
    case old of
        Evergreen.V13.DeepView.NextUp ->
            Evergreen.V14.DeepView.NextUp

        Evergreen.V13.DeepView.Choosing p0 ->
            Evergreen.V14.DeepView.Choosing p0

        Evergreen.V13.DeepView.Lighting p0 ->
            Evergreen.V14.DeepView.Lighting p0

        Evergreen.V13.DeepView.Revealed ->
            Evergreen.V14.DeepView.Revealed

        Evergreen.V13.DeepView.GameOver ->
            Evergreen.V14.DeepView.GameOver


migrate_Deep_Action : Evergreen.V13.Deep.Action -> Evergreen.V14.Deep.Action
migrate_Deep_Action old =
    case old of
        Evergreen.V13.Deep.ClaimHiding ->
            Evergreen.V14.Deep.ClaimHiding

        Evergreen.V13.Deep.ReleaseHiding ->
            Evergreen.V14.Deep.ReleaseHiding

        Evergreen.V13.Deep.PickHider p0 ->
            Evergreen.V14.Deep.PickHider p0

        Evergreen.V13.Deep.SetHider p0 ->
            Evergreen.V14.Deep.SetHider p0

        Evergreen.V13.Deep.OtherWords ->
            Evergreen.V14.Deep.OtherWords

        Evergreen.V13.Deep.SaidIt ->
            Evergreen.V14.Deep.SaidIt

        Evergreen.V13.Deep.PutAway ->
            Evergreen.V14.Deep.PutAway

        Evergreen.V13.Deep.Aim p0 ->
            Evergreen.V14.Deep.Aim p0

        Evergreen.V13.Deep.Dive p0 ->
            Evergreen.V14.Deep.Dive p0

        Evergreen.V13.Deep.Shine p0 ->
            Evergreen.V14.Deep.Shine p0

        Evergreen.V13.Deep.NextClue ->
            Evergreen.V14.Deep.NextClue

        Evergreen.V13.Deep.SkipClue ->
            Evergreen.V14.Deep.SkipClue

        Evergreen.V13.Deep.DiveAgain ->
            Evergreen.V14.Deep.DiveAgain

        Evergreen.V13.Deep.AdjustPoints p0 p1 ->
            Evergreen.V14.Deep.AdjustPoints p0 p1

        Evergreen.V13.Deep.Finish ->
            Evergreen.V14.Deep.Finish


migrate_Deep_Game : Evergreen.V13.Deep.Game -> Evergreen.V14.Deep.Game
migrate_Deep_Game old =
    { state = old.state |> migrate_Deep_State
    , history = old.history |> List.map migrate_Deep_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Deep_Stage : Evergreen.V13.Deep.Stage -> Evergreen.V14.Deep.Stage
migrate_Deep_Stage old =
    case old of
        Evergreen.V13.Deep.Hiding ->
            Evergreen.V14.Deep.Hiding

        Evergreen.V13.Deep.Diving p0 ->
            Evergreen.V14.Deep.Diving p0

        Evergreen.V13.Deep.Pointing p0 ->
            Evergreen.V14.Deep.Pointing p0

        Evergreen.V13.Deep.Found ->
            Evergreen.V14.Deep.Found

        Evergreen.V13.Deep.Over ->
            Evergreen.V14.Deep.Over


migrate_Deep_State : Evergreen.V13.Deep.State -> Evergreen.V14.Deep.State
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


migrate_Depths_Pair : Evergreen.V13.Depths.Pair -> Evergreen.V14.Depths.Pair
migrate_Depths_Pair old =
    old


migrate_Game_Action : Evergreen.V13.Game.Action -> Evergreen.V14.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V13.Game.ChooseMode p0 ->
            Evergreen.V14.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V13.Game.SwitchTo p0 ->
            Evergreen.V14.Game.SwitchTo (p0 |> migrate_Game_Mode)

        Evergreen.V13.Game.InThings p0 ->
            Evergreen.V14.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V13.Game.InDeep p0 ->
            Evergreen.V14.Game.InDeep (p0 |> migrate_Deep_Action)

        Evergreen.V13.Game.SetFirstTo p0 ->
            Evergreen.V14.Game.SetFirstTo p0

        Evergreen.V13.Game.Join p0 p1 ->
            Evergreen.V14.Game.Join p0 p1

        Evergreen.V13.Game.Rename p0 p1 ->
            Evergreen.V14.Game.Rename p0 p1

        Evergreen.V13.Game.SetEmblem p0 p1 ->
            Evergreen.V14.Game.SetEmblem p0 p1

        Evergreen.V13.Game.SetWord p0 p1 p2 ->
            Evergreen.V14.Game.SetWord p0 p1 p2

        Evergreen.V13.Game.Finalize p0 ->
            Evergreen.V14.Game.Finalize p0

        Evergreen.V13.Game.Unfinalize p0 ->
            Evergreen.V14.Game.Unfinalize p0

        Evergreen.V13.Game.RemovePlayer p0 ->
            Evergreen.V14.Game.RemovePlayer p0

        Evergreen.V13.Game.MovePlayer p0 p1 ->
            Evergreen.V14.Game.MovePlayer p0 p1

        Evergreen.V13.Game.ShuffleTeams ->
            Evergreen.V14.Game.ShuffleTeams

        Evergreen.V13.Game.SetTeamCount p0 ->
            Evergreen.V14.Game.SetTeamCount p0

        Evergreen.V13.Game.RenameTeam p0 p1 ->
            Evergreen.V14.Game.RenameTeam p0 p1

        Evergreen.V13.Game.LetTeamBehindStart p0 ->
            Evergreen.V14.Game.LetTeamBehindStart p0

        Evergreen.V13.Game.ShowOff p0 ->
            Evergreen.V14.Game.ShowOff p0

        Evergreen.V13.Game.StealHat p0 p1 ->
            Evergreen.V14.Game.StealHat p0 p1

        Evergreen.V13.Game.PickRide p0 p1 ->
            Evergreen.V14.Game.PickRide p0 (p1 |> migrate_Rides_Ride)

        Evergreen.V13.Game.PickColor p0 p1 ->
            Evergreen.V14.Game.PickColor p0 (p1 |> migrate_TeamColor_TeamColor)

        Evergreen.V13.Game.SetWordsPerPlayer p0 ->
            Evergreen.V14.Game.SetWordsPerPlayer p0

        Evergreen.V13.Game.StartGame ->
            Evergreen.V14.Game.StartGame

        Evergreen.V13.Game.ClaimClues ->
            Evergreen.V14.Game.ClaimClues

        Evergreen.V13.Game.PickClueGiver p0 ->
            Evergreen.V14.Game.PickClueGiver p0

        Evergreen.V13.Game.ReleaseClues ->
            Evergreen.V14.Game.ReleaseClues

        Evergreen.V13.Game.StartClock ->
            Evergreen.V14.Game.StartClock

        Evergreen.V13.Game.OfferDare p0 p1 ->
            Evergreen.V14.Game.OfferDare p0 p1

        Evergreen.V13.Game.WithdrawDare ->
            Evergreen.V14.Game.WithdrawDare

        Evergreen.V13.Game.TakeDare ->
            Evergreen.V14.Game.TakeDare

        Evergreen.V13.Game.JudgeDare p0 ->
            Evergreen.V14.Game.JudgeDare p0

        Evergreen.V13.Game.Guessed p0 ->
            Evergreen.V14.Game.Guessed p0

        Evergreen.V13.Game.Skip p0 ->
            Evergreen.V14.Game.Skip p0

        Evergreen.V13.Game.UndoGuess ->
            Evergreen.V14.Game.UndoGuess

        Evergreen.V13.Game.Pause ->
            Evergreen.V14.Game.Pause

        Evergreen.V13.Game.Resume ->
            Evergreen.V14.Game.Resume

        Evergreen.V13.Game.AdjustTime p0 ->
            Evergreen.V14.Game.AdjustTime p0

        Evergreen.V13.Game.EndTurn ->
            Evergreen.V14.Game.EndTurn

        Evergreen.V13.Game.ReopenTurn ->
            Evergreen.V14.Game.ReopenTurn

        Evergreen.V13.Game.CountInPlay ->
            Evergreen.V14.Game.CountInPlay

        Evergreen.V13.Game.TakeBack p0 ->
            Evergreen.V14.Game.TakeBack p0

        Evergreen.V13.Game.SetUpTeam p0 ->
            Evergreen.V14.Game.SetUpTeam p0

        Evergreen.V13.Game.AdjustScore p0 p1 ->
            Evergreen.V14.Game.AdjustScore p0 p1

        Evergreen.V13.Game.NextRound ->
            Evergreen.V14.Game.NextRound

        Evergreen.V13.Game.RestartRound ->
            Evergreen.V14.Game.RestartRound

        Evergreen.V13.Game.Undo ->
            Evergreen.V14.Game.Undo

        Evergreen.V13.Game.BackToLobby ->
            Evergreen.V14.Game.BackToLobby

        Evergreen.V13.Game.PlayAgain ->
            Evergreen.V14.Game.PlayAgain

        Evergreen.V13.Game.MakeHost p0 ->
            Evergreen.V14.Game.MakeHost p0

        Evergreen.V13.Game.BecomeHost ->
            Evergreen.V14.Game.BecomeHost


migrate_Game_Clock : Evergreen.V13.Game.Clock -> Evergreen.V14.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V13.Game.Running p0 ->
            Evergreen.V14.Game.Running p0

        Evergreen.V13.Game.Paused p0 ->
            Evergreen.V14.Game.Paused p0


migrate_Game_Game : Evergreen.V13.Game.Game -> Evergreen.V14.Game.Game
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


migrate_Game_Job : Evergreen.V13.Game.Job -> Evergreen.V14.Game.Job
migrate_Game_Job old =
    case old of
        Evergreen.V13.Game.PicksRide ->
            Evergreen.V14.Game.PicksRide

        Evergreen.V13.Game.PicksColor ->
            Evergreen.V14.Game.PicksColor

        Evergreen.V13.Game.PicksName ->
            Evergreen.V14.Game.PicksName


migrate_Game_LastTurn : Evergreen.V13.Game.LastTurn -> Evergreen.V14.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V13.Game.Mode -> Evergreen.V14.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V13.Game.Fishbowl ->
            Evergreen.V14.Game.Fishbowl

        Evergreen.V13.Game.Things ->
            Evergreen.V14.Game.Things

        Evergreen.V13.Game.DeepDown ->
            Evergreen.V14.Game.DeepDown


migrate_Game_Phase : Evergreen.V13.Game.Phase -> Evergreen.V14.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V13.Game.Lobby ->
            Evergreen.V14.Game.Lobby

        Evergreen.V13.Game.Playing p0 ->
            Evergreen.V14.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V13.Game.PlayingThings p0 ->
            Evergreen.V14.Game.PlayingThings (p0 |> migrate_Things_Game)

        Evergreen.V13.Game.PlayingDeep p0 ->
            Evergreen.V14.Game.PlayingDeep (p0 |> migrate_Deep_Game)


migrate_Game_Player : Evergreen.V13.Game.Player -> Evergreen.V14.Game.Player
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


{-| A room that was reading out answers does what going back to the lobby does.
-}
migrate_Game_Room : Evergreen.V13.Game.Room -> Evergreen.V14.Game.Room
migrate_Game_Room old =
    let
        interrupted =
            case old.phase of
                Evergreen.V13.Game.PlayingThings game ->
                    case game.state.stage of
                        Evergreen.V13.Things.Reading _ ->
                            Just game

                        _ ->
                            Nothing

                _ ->
                    Nothing

        player _ one =
            let
                migrated =
                    migrate_Game_Player one
            in
            if interrupted == Nothing then
                migrated

            else
                { migrated | cluesGiven = 0, robbed = Nothing }
    in
    { code = old.code
    , createdAt = old.createdAt
    , mode = old.mode |> migrate_Game_Mode
    , hosts = old.hosts
    , wordsPerPlayer = old.wordsPerPlayer
    , wordSet = old.wordSet
    , teamNames = old.teamNames
    , teamBehindStarts = old.teamBehindStarts
    , players = old.players |> Dict.map player
    , nextPlayerId = old.nextPlayerId
    , phase =
        if interrupted == Nothing then
            old.phase |> migrate_Game_Phase

        else
            Evergreen.V14.Game.Lobby
    , history = old.history |> List.map migrate_Game_Game
    , seed = old.seed
    , promptsSeen = interrupted |> Maybe.map .seen |> Maybe.withDefault old.promptsSeen
    , pairsSeen = old.pairsSeen
    , firstTo = old.firstTo
    , theft =
        if interrupted == Nothing then
            old.theft |> Maybe.map migrate_Game_Theft

        else
            Nothing
    , thefts = old.thefts
    , rides = old.rides |> Dict.map (\_ -> migrate_Rides_Ride)
    , colors = old.colors |> List.map migrate_TeamColor_TeamColor
    }


migrate_Game_Stage : Evergreen.V13.Game.Stage -> Evergreen.V14.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V13.Game.Between ->
            Evergreen.V14.Game.Between

        Evergreen.V13.Game.Ready p0 ->
            Evergreen.V14.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V13.Game.Guessing p0 ->
            Evergreen.V14.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V13.Game.RoundBreak p0 ->
            Evergreen.V14.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V13.Game.LastDare ->
            Evergreen.V14.Game.LastDare

        Evergreen.V13.Game.Over ->
            Evergreen.V14.Game.Over


migrate_Game_Theft : Evergreen.V13.Game.Theft -> Evergreen.V14.Game.Theft
migrate_Game_Theft old =
    { thief = old.thief
    , victim = old.victim
    , hat = old.hat |> migrate_Hats_Hat
    }


migrate_Game_Turn : Evergreen.V13.Game.Turn -> Evergreen.V14.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_Hats_Hat : Evergreen.V13.Hats.Hat -> Evergreen.V14.Hats.Hat
migrate_Hats_Hat old =
    case old of
        Evergreen.V13.Hats.Bowler ->
            Evergreen.V14.Hats.Bowler

        Evergreen.V13.Hats.Beret ->
            Evergreen.V14.Hats.Beret

        Evergreen.V13.Hats.Stetson ->
            Evergreen.V14.Hats.Stetson

        Evergreen.V13.Hats.FlatCap ->
            Evergreen.V14.Hats.FlatCap

        Evergreen.V13.Hats.Beanie ->
            Evergreen.V14.Hats.Beanie

        Evergreen.V13.Hats.CaptainsCap ->
            Evergreen.V14.Hats.CaptainsCap

        Evergreen.V13.Hats.SantaHat ->
            Evergreen.V14.Hats.SantaHat

        Evergreen.V13.Hats.PirateHat ->
            Evergreen.V14.Hats.PirateHat


migrate_Recap_Recap : Evergreen.V13.Recap.Recap -> Evergreen.V14.Recap.Recap
migrate_Recap_Recap old =
    { why = old.why |> migrate_Recap_Why
    , was = old.was
    }


migrate_Recap_Why : Evergreen.V13.Recap.Why -> Evergreen.V14.Recap.Why
migrate_Recap_Why old =
    case old of
        Evergreen.V13.Recap.Started ->
            Evergreen.V14.Recap.Started

        Evergreen.V13.Recap.TurnEnded ->
            Evergreen.V14.Recap.TurnEnded

        Evergreen.V13.Recap.DareJudged ->
            Evergreen.V14.Recap.DareJudged


migrate_Rides_Ride : Evergreen.V13.Rides.Ride -> Evergreen.V14.Rides.Ride
migrate_Rides_Ride old =
    case old of
        Evergreen.V13.Rides.PirateShip ->
            Evergreen.V14.Rides.PirateShip

        Evergreen.V13.Rides.Submarine ->
            Evergreen.V14.Rides.Submarine

        Evergreen.V13.Rides.Canoe ->
            Evergreen.V14.Rides.Canoe

        Evergreen.V13.Rides.Bathtub ->
            Evergreen.V14.Rides.Bathtub

        Evergreen.V13.Rides.Couch ->
            Evergreen.V14.Rides.Couch

        Evergreen.V13.Rides.SantasSleigh ->
            Evergreen.V14.Rides.SantasSleigh


migrate_RoomView_Boat : Evergreen.V13.RoomView.Boat -> Evergreen.V14.RoomView.Boat
migrate_RoomView_Boat old =
    { team = old.team
    , color = old.color |> migrate_TeamColor_TeamColor
    , ride = old.ride |> Maybe.map migrate_Rides_Ride
    , captain = old.captain
    , painter = old.painter
    , namer = old.namer
    , upForGrabs = old.upForGrabs |> List.map migrate_Game_Job
    }


migrate_RoomView_GameView : Evergreen.V13.RoomView.GameView -> Evergreen.V14.RoomView.GameView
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


migrate_RoomView_LastTurnView : Evergreen.V13.RoomView.LastTurnView -> Evergreen.V14.RoomView.LastTurnView
migrate_RoomView_LastTurnView old =
    { team = old.team
    , player = old.player
    , guessed = old.guessed
    , canFix = old.canFix
    , wordInPlay = old.wordInPlay
    , sameRound = old.sameRound
    , remark = old.remark |> Maybe.map migrate_Awards_Award
    }


migrate_RoomView_Mine : Evergreen.V13.RoomView.Mine -> Evergreen.V14.RoomView.Mine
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


migrate_RoomView_Moment : Evergreen.V13.RoomView.Moment -> Evergreen.V14.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V13.RoomView.BetweenTurns ->
            Evergreen.V14.RoomView.BetweenTurns

        Evergreen.V13.RoomView.GettingReady p0 ->
            Evergreen.V14.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V13.RoomView.Guessing p0 ->
            Evergreen.V14.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V13.RoomView.BetweenRounds p0 ->
            Evergreen.V14.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V13.RoomView.SettlingTheLastDare ->
            Evergreen.V14.RoomView.SettlingTheLastDare

        Evergreen.V13.RoomView.GameOver ->
            Evergreen.V14.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V13.RoomView.Person -> Evergreen.V14.RoomView.Person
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


migrate_RoomView_RoomView : Evergreen.V13.RoomView.RoomView -> Evergreen.V14.RoomView.RoomView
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
    , things = old.things |> Maybe.andThen migrate_ThingsView_ThingsView
    , deep = old.deep |> Maybe.map migrate_DeepView_DeepView
    , firstTo = old.firstTo
    }


migrate_RoomView_TurnView : Evergreen.V13.RoomView.TurnView -> Evergreen.V14.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_TeamColor_TeamColor : Evergreen.V13.TeamColor.TeamColor -> Evergreen.V14.TeamColor.TeamColor
migrate_TeamColor_TeamColor old =
    case old of
        Evergreen.V13.TeamColor.Coral ->
            Evergreen.V14.TeamColor.Coral

        Evergreen.V13.TeamColor.Lagoon ->
            Evergreen.V14.TeamColor.Lagoon

        Evergreen.V13.TeamColor.Kelp ->
            Evergreen.V14.TeamColor.Kelp

        Evergreen.V13.TeamColor.Moonlight ->
            Evergreen.V14.TeamColor.Moonlight

        Evergreen.V13.TeamColor.Flamingo ->
            Evergreen.V14.TeamColor.Flamingo

        Evergreen.V13.TeamColor.Tangerine ->
            Evergreen.V14.TeamColor.Tangerine


{-| Nothing while answers were being read out, since that room is in the lobby now.
-}
migrate_ThingsView_Moment : Evergreen.V13.ThingsView.Moment -> Maybe Evergreen.V14.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V13.ThingsView.ChoosingPrompt p0 ->
            Just (Evergreen.V14.ThingsView.ChoosingPrompt p0)

        Evergreen.V13.ThingsView.WritingAnswers p0 ->
            Just (Evergreen.V14.ThingsView.WritingAnswers p0)

        Evergreen.V13.ThingsView.ReadingAnswers _ ->
            Nothing

        Evergreen.V13.ThingsView.GameOver ->
            Just Evergreen.V14.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V13.ThingsView.ThingsView -> Maybe Evergreen.V14.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    migrate_ThingsView_Moment old.moment
        |> Maybe.map
            (\moment ->
                { round = old.round
                , judge = old.judge
                , judgeClaimed = old.judgeClaimed
                , judgeHere = old.judgeHere
                , points = old.points
                , canUndo = False
                , undoLosesAnswers = False
                , moment = moment
                }
            )


migrate_Things_Action : Evergreen.V13.Things.Action -> Evergreen.V14.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V13.Things.ClaimJudge ->
            Evergreen.V14.Things.ClaimJudge

        Evergreen.V13.Things.ReleaseJudge ->
            Evergreen.V14.Things.ReleaseJudge

        Evergreen.V13.Things.SetJudge p0 ->
            Evergreen.V14.Things.SetJudge p0

        Evergreen.V13.Things.PickPrompt p0 ->
            Evergreen.V14.Things.PickPrompt p0

        Evergreen.V13.Things.OtherPrompts ->
            Evergreen.V14.Things.OtherPrompts

        Evergreen.V13.Things.ChangePrompt ->
            Evergreen.V14.Things.ChangePrompt

        Evergreen.V13.Things.WriteAnswer p0 p1 ->
            Evergreen.V14.Things.WriteAnswer p0 p1

        Evergreen.V13.Things.EditAnswer p0 ->
            Evergreen.V14.Things.EditAnswer p0

        Evergreen.V13.Things.StartReading ->
            Evergreen.V14.Things.StartReading

        Evergreen.V13.Things.Award p0 p1 ->
            -- Only rounds that are gone now had these, so it does nothing.
            Evergreen.V14.Things.GuessedRight p0 (Maybe.withDefault 0 p1)

        Evergreen.V13.Things.NextPrompt ->
            Evergreen.V14.Things.NextPrompt

        Evergreen.V13.Things.AdjustPoints p0 p1 ->
            Evergreen.V14.Things.AdjustPoints p0 p1

        Evergreen.V13.Things.Finish ->
            Evergreen.V14.Things.Finish


migrate_Things_Game : Evergreen.V13.Things.Game -> Evergreen.V14.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State

    -- These can hold rounds from before there were turns.
    , history = []
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Read : Evergreen.V13.Things.Read -> Evergreen.V14.Things.Read
migrate_Things_Read old =
    { round = old.round
    , card = old.card
    , by = old.by
    , guessedBy = old.guessedBy
    , place = old.place
    , text = Nothing

    -- Back then anybody could guess the judge.
    , judge = False
    }


migrate_Things_Stage : Evergreen.V13.Things.Stage -> Evergreen.V14.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V13.Things.Choosing p0 ->
            Evergreen.V14.Things.Choosing p0

        Evergreen.V13.Things.Writing p0 ->
            Evergreen.V14.Things.Writing p0

        Evergreen.V13.Things.Reading p0 ->
            -- Rooms in this stage go back to the lobby, so this is never used.
            Evergreen.V14.Things.Reading
                { prompt = p0.prompt
                , answers = p0.answers
                , latest = p0.latest
                , turn = Nothing
                , haul = []
                , bonus = Nothing
                , slip = Nothing
                }

        Evergreen.V13.Things.Over ->
            Evergreen.V14.Things.Over


migrate_Things_State : Evergreen.V13.Things.State -> Evergreen.V14.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = old.log |> List.map migrate_Things_Read
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_BackendMsg : Evergreen.V13.Types.BackendMsg -> Evergreen.V14.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V13.Types.Connected p0 p1 ->
            Evergreen.V14.Types.Connected p0 p1

        Evergreen.V13.Types.Disconnected p0 p1 ->
            Evergreen.V14.Types.Disconnected p0 p1

        Evergreen.V13.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V14.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V13.Types.CheckedClocks p0 ->
            Evergreen.V14.Types.CheckedClocks p0


migrate_Types_FrontendMsg : Evergreen.V13.Types.FrontendMsg -> Evergreen.V14.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V13.Types.UrlClicked p0 ->
            Evergreen.V14.Types.UrlClicked p0

        Evergreen.V13.Types.UrlChanged p0 ->
            Evergreen.V14.Types.UrlChanged p0

        Evergreen.V13.Types.Started p0 ->
            Evergreen.V14.Types.Started p0

        Evergreen.V13.Types.Ticked p0 ->
            Evergreen.V14.Types.Ticked p0

        Evergreen.V13.Types.Received p0 p1 ->
            Evergreen.V14.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V13.Types.PressedCreateRoom ->
            Evergreen.V14.Types.PressedCreateRoom

        Evergreen.V13.Types.TypedCode p0 ->
            Evergreen.V14.Types.TypedCode p0

        Evergreen.V13.Types.PressedOpenCode ->
            Evergreen.V14.Types.PressedOpenCode

        Evergreen.V13.Types.TypedName p0 ->
            Evergreen.V14.Types.TypedName p0

        Evergreen.V13.Types.PickedCreature p0 ->
            Evergreen.V14.Types.PickedCreature p0

        Evergreen.V13.Types.ShowedOff p0 ->
            Evergreen.V14.Types.ShowedOff p0

        Evergreen.V13.Types.PressedJoin ->
            Evergreen.V14.Types.PressedJoin

        Evergreen.V13.Types.PressedWatch ->
            Evergreen.V14.Types.PressedWatch

        Evergreen.V13.Types.PressedAddPerson ->
            Evergreen.V14.Types.PressedAddPerson

        Evergreen.V13.Types.PressedCancelAdd ->
            Evergreen.V14.Types.PressedCancelAdd

        Evergreen.V13.Types.TypedWord p0 p1 p2 ->
            Evergreen.V14.Types.TypedWord p0 p1 p2

        Evergreen.V13.Types.TypedPrompt p0 ->
            Evergreen.V14.Types.TypedPrompt p0

        Evergreen.V13.Types.TypedAnswer p0 p1 ->
            Evergreen.V14.Types.TypedAnswer p0 p1

        Evergreen.V13.Types.PressedAnswer p0 ->
            Evergreen.V14.Types.PressedAnswer p0

        Evergreen.V13.Types.PressedAnswerCard _ ->
            -- Tapping an answer used to open it. Now this only closes a question.
            Evergreen.V14.Types.ChangedMind

        Evergreen.V13.Types.PressedShare p0 ->
            Evergreen.V14.Types.PressedShare p0

        Evergreen.V13.Types.PressedMute ->
            Evergreen.V14.Types.PressedMute

        Evergreen.V13.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V14.Types.PressedRenameTeam p0 p1

        Evergreen.V13.Types.TypedTeamName p0 ->
            Evergreen.V14.Types.TypedTeamName p0

        Evergreen.V13.Types.PressedSaveTeamName ->
            Evergreen.V14.Types.PressedSaveTeamName

        Evergreen.V13.Types.PressedHost ->
            Evergreen.V14.Types.PressedHost

        Evergreen.V13.Types.PickedHostTab p0 ->
            Evergreen.V14.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V13.Types.PressedPerson p0 ->
            Evergreen.V14.Types.PressedPerson p0

        Evergreen.V13.Types.Asked p0 ->
            Evergreen.V14.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V13.Types.Did p0 ->
            Evergreen.V14.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V13.Types.ChangedMind ->
            Evergreen.V14.Types.ChangedMind

        Evergreen.V13.Types.PressedSkipTitles ->
            Evergreen.V14.Types.PressedSkipTitles

        Evergreen.V13.Types.PressedSkipRecap ->
            Evergreen.V14.Types.PressedSkipRecap

        Evergreen.V13.Types.GrabbedDepth p0 ->
            Evergreen.V14.Types.GrabbedDepth p0

        Evergreen.V13.Types.DraggedDepth p0 ->
            Evergreen.V14.Types.DraggedDepth p0

        Evergreen.V13.Types.LetGoOfDepth ->
            Evergreen.V14.Types.LetGoOfDepth

        Evergreen.V13.Types.NudgedDepth p0 ->
            Evergreen.V14.Types.NudgedDepth p0

        Evergreen.V13.Types.PointedFlashlight p0 ->
            Evergreen.V14.Types.PointedFlashlight p0

        Evergreen.V13.Types.KeepsStill p0 ->
            Evergreen.V14.Types.KeepsStill p0


migrate_Types_HostTab : Evergreen.V13.Types.HostTab -> Evergreen.V14.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V13.Types.NowTab ->
            Evergreen.V14.Types.NowTab

        Evergreen.V13.Types.PeopleTab ->
            Evergreen.V14.Types.PeopleTab

        Evergreen.V13.Types.GameTab ->
            Evergreen.V14.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V13.Types.RoomStatus -> Evergreen.V14.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V13.Types.NoRoom ->
            Evergreen.V14.Types.NoRoom

        Evergreen.V13.Types.Opening p0 ->
            Evergreen.V14.Types.Opening p0

        Evergreen.V13.Types.Missing p0 ->
            Evergreen.V14.Types.Missing p0

        Evergreen.V13.Types.InRoom p0 ->
            Evergreen.V14.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V13.Types.MeetingRegulars p0 ->
            Evergreen.V14.Types.MeetingRegulars p0


migrate_Types_ToBackend : Evergreen.V13.Types.ToBackend -> Evergreen.V14.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V13.Types.CreateRoom ->
            Evergreen.V14.Types.CreateRoom

        Evergreen.V13.Types.OpenRoom p0 ->
            Evergreen.V14.Types.OpenRoom p0

        Evergreen.V13.Types.Do p0 p1 ->
            Evergreen.V14.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_ToFrontend : Evergreen.V13.Types.ToFrontend -> Evergreen.V14.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V13.Types.Hello ->
            Evergreen.V14.Types.Hello

        Evergreen.V13.Types.RoomIs p0 ->
            Evergreen.V14.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V13.Types.NoSuchRoom p0 ->
            Evergreen.V14.Types.NoSuchRoom p0
