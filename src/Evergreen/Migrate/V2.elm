module Evergreen.Migrate.V2 exposing (..)

{-| Rooms from before Things existed carry on as Fishbowl rooms.
-}

import Dict
import Evergreen.V1.Game
import Evergreen.V1.RoomView
import Evergreen.V1.Types
import Evergreen.V2.Game
import Evergreen.V2.RoomView
import Evergreen.V2.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe
import Set


frontendModel : Evergreen.V1.Types.FrontendModel -> ModelMigration Evergreen.V2.Types.FrontendModel Evergreen.V2.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V1.Types.BackendModel -> ModelMigration Evergreen.V2.Types.BackendModel Evergreen.V2.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V1.Types.FrontendMsg -> MsgMigration Evergreen.V2.Types.FrontendMsg Evergreen.V2.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V1.Types.ToBackend -> MsgMigration Evergreen.V2.Types.ToBackend Evergreen.V2.Types.BackendMsg
toBackend old =
    MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V1.Types.BackendMsg -> MsgMigration Evergreen.V2.Types.BackendMsg Evergreen.V2.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V1.Types.ToFrontend -> MsgMigration Evergreen.V2.Types.ToFrontend Evergreen.V2.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V1.Types.BackendModel -> Evergreen.V2.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V1.Types.FrontendModel -> Evergreen.V2.Types.FrontendModel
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
    , answerDrafts = Dict.empty
    , promptDraft = ""
    , openAnswer = Nothing
    , hostOpen = old.hostOpen
    , hostTab = old.hostTab |> migrate_Types_HostTab
    , editing = old.editing
    , confirming = old.confirming |> Maybe.map migrate_Game_Action
    , shared = old.shared
    }


migrate_Game_Action : Evergreen.V1.Game.Action -> Evergreen.V2.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V1.Game.Join p0 p1 ->
            Evergreen.V2.Game.Join p0 p1

        Evergreen.V1.Game.Rename p0 p1 ->
            Evergreen.V2.Game.Rename p0 p1

        Evergreen.V1.Game.SetEmblem p0 p1 ->
            Evergreen.V2.Game.SetEmblem p0 p1

        Evergreen.V1.Game.SetWord p0 p1 p2 ->
            Evergreen.V2.Game.SetWord p0 p1 p2

        Evergreen.V1.Game.Finalize p0 ->
            Evergreen.V2.Game.Finalize p0

        Evergreen.V1.Game.Unfinalize p0 ->
            Evergreen.V2.Game.Unfinalize p0

        Evergreen.V1.Game.RemovePlayer p0 ->
            Evergreen.V2.Game.RemovePlayer p0

        Evergreen.V1.Game.MovePlayer p0 p1 ->
            Evergreen.V2.Game.MovePlayer p0 p1

        Evergreen.V1.Game.ShuffleTeams ->
            Evergreen.V2.Game.ShuffleTeams

        Evergreen.V1.Game.SetTeamCount p0 ->
            Evergreen.V2.Game.SetTeamCount p0

        Evergreen.V1.Game.RenameTeam p0 p1 ->
            Evergreen.V2.Game.RenameTeam p0 p1

        Evergreen.V1.Game.SetWordsPerPlayer p0 ->
            Evergreen.V2.Game.SetWordsPerPlayer p0

        Evergreen.V1.Game.StartGame ->
            Evergreen.V2.Game.StartGame

        Evergreen.V1.Game.ClaimClues ->
            Evergreen.V2.Game.ClaimClues

        Evergreen.V1.Game.PickClueGiver p0 ->
            Evergreen.V2.Game.PickClueGiver p0

        Evergreen.V1.Game.ReleaseClues ->
            Evergreen.V2.Game.ReleaseClues

        Evergreen.V1.Game.StartClock ->
            Evergreen.V2.Game.StartClock

        Evergreen.V1.Game.Guessed p0 ->
            Evergreen.V2.Game.Guessed p0

        Evergreen.V1.Game.Skip p0 ->
            Evergreen.V2.Game.Skip p0

        Evergreen.V1.Game.UndoGuess ->
            Evergreen.V2.Game.UndoGuess

        Evergreen.V1.Game.Pause ->
            Evergreen.V2.Game.Pause

        Evergreen.V1.Game.Resume ->
            Evergreen.V2.Game.Resume

        Evergreen.V1.Game.AdjustTime p0 ->
            Evergreen.V2.Game.AdjustTime p0

        Evergreen.V1.Game.EndTurn ->
            Evergreen.V2.Game.EndTurn

        Evergreen.V1.Game.ReopenTurn ->
            Evergreen.V2.Game.ReopenTurn

        Evergreen.V1.Game.CountInPlay ->
            Evergreen.V2.Game.CountInPlay

        Evergreen.V1.Game.TakeBack p0 ->
            Evergreen.V2.Game.TakeBack p0

        Evergreen.V1.Game.SetUpTeam p0 ->
            Evergreen.V2.Game.SetUpTeam p0

        Evergreen.V1.Game.AdjustScore p0 p1 ->
            Evergreen.V2.Game.AdjustScore p0 p1

        Evergreen.V1.Game.NextRound ->
            Evergreen.V2.Game.NextRound

        Evergreen.V1.Game.RestartRound ->
            Evergreen.V2.Game.RestartRound

        Evergreen.V1.Game.Undo ->
            Evergreen.V2.Game.Undo

        Evergreen.V1.Game.BackToLobby ->
            Evergreen.V2.Game.BackToLobby

        Evergreen.V1.Game.PlayAgain ->
            Evergreen.V2.Game.PlayAgain

        Evergreen.V1.Game.MakeHost p0 ->
            Evergreen.V2.Game.MakeHost p0

        Evergreen.V1.Game.BecomeHost ->
            Evergreen.V2.Game.BecomeHost


migrate_Game_Clock : Evergreen.V1.Game.Clock -> Evergreen.V2.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V1.Game.Running p0 ->
            Evergreen.V2.Game.Running p0

        Evergreen.V1.Game.Paused p0 ->
            Evergreen.V2.Game.Paused p0


migrate_Game_Game : Evergreen.V1.Game.Game -> Evergreen.V2.Game.Game
migrate_Game_Game old =
    { round = old.round
    , words = old.words
    , bowl = old.bowl
    , solved = old.solved
    , adjustments = old.adjustments
    , upTeam = old.upTeam
    , nextTurnMs = old.nextTurnMs
    , turnCount = old.turnCount
    , lastTurn = old.lastTurn |> Maybe.map migrate_Game_LastTurn
    , stage = old.stage |> migrate_Game_Stage
    }


migrate_Game_LastTurn : Evergreen.V1.Game.LastTurn -> Evergreen.V2.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Phase : Evergreen.V1.Game.Phase -> Evergreen.V2.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V1.Game.Lobby ->
            Evergreen.V2.Game.Lobby

        Evergreen.V1.Game.Playing p0 ->
            Evergreen.V2.Game.Playing (p0 |> migrate_Game_Game)


migrate_Game_Room : Evergreen.V1.Game.Room -> Evergreen.V2.Game.Room
migrate_Game_Room old =
    { code = old.code
    , createdAt = old.createdAt
    , mode = Evergreen.V2.Game.Fishbowl
    , hosts = old.hosts
    , wordsPerPlayer = old.wordsPerPlayer
    , teamNames = old.teamNames
    , players = old.players
    , nextPlayerId = old.nextPlayerId
    , phase = old.phase |> migrate_Game_Phase
    , history = old.history |> List.map migrate_Game_Game
    , seed = old.seed
    , promptsSeen = Set.empty
    }


migrate_Game_Stage : Evergreen.V1.Game.Stage -> Evergreen.V2.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V1.Game.Between ->
            Evergreen.V2.Game.Between

        Evergreen.V1.Game.Ready p0 ->
            Evergreen.V2.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V1.Game.Guessing p0 ->
            Evergreen.V2.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V1.Game.RoundBreak p0 ->
            Evergreen.V2.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V1.Game.Over ->
            Evergreen.V2.Game.Over


migrate_Game_Turn : Evergreen.V1.Game.Turn -> Evergreen.V2.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_RoomView_GameView : Evergreen.V1.RoomView.GameView -> Evergreen.V2.RoomView.GameView
migrate_RoomView_GameView old =
    { round = old.round
    , wordsLeft = old.wordsLeft
    , wordsTotal = old.wordsTotal
    , scores = old.scores
    , upTeam = old.upTeam
    , suggested = old.suggested
    , nextTurnMs = old.nextTurnMs
    , last = old.last
    , moment = old.moment |> migrate_RoomView_Moment
    }


migrate_RoomView_Moment : Evergreen.V1.RoomView.Moment -> Evergreen.V2.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V1.RoomView.BetweenTurns ->
            Evergreen.V2.RoomView.BetweenTurns

        Evergreen.V1.RoomView.GettingReady p0 ->
            Evergreen.V2.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V1.RoomView.Guessing p0 ->
            Evergreen.V2.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V1.RoomView.BetweenRounds p0 ->
            Evergreen.V2.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V1.RoomView.GameOver ->
            Evergreen.V2.RoomView.GameOver


migrate_RoomView_RoomView : Evergreen.V1.RoomView.RoomView -> Evergreen.V2.RoomView.RoomView
migrate_RoomView_RoomView old =
    { code = old.code
    , mode = Evergreen.V2.Game.Fishbowl
    , serverNow = old.serverNow
    , isHost = old.isHost
    , hostHere = old.hostHere
    , wordsPerPlayer = old.wordsPerPlayer
    , teamNames = old.teamNames
    , mine = old.mine
    , people = old.people
    , canUndo = old.canUndo
    , game = old.game |> Maybe.map migrate_RoomView_GameView
    , things = Nothing
    }


migrate_RoomView_TurnView : Evergreen.V1.RoomView.TurnView -> Evergreen.V2.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_Types_BackendMsg : Evergreen.V1.Types.BackendMsg -> Evergreen.V2.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V1.Types.Connected p0 p1 ->
            Evergreen.V2.Types.Connected p0 p1

        Evergreen.V1.Types.Disconnected p0 p1 ->
            Evergreen.V2.Types.Disconnected p0 p1

        Evergreen.V1.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V2.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V1.Types.CheckedClocks p0 ->
            Evergreen.V2.Types.CheckedClocks p0


migrate_Types_FrontendMsg : Evergreen.V1.Types.FrontendMsg -> Evergreen.V2.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V1.Types.UrlClicked p0 ->
            Evergreen.V2.Types.UrlClicked p0

        Evergreen.V1.Types.UrlChanged p0 ->
            Evergreen.V2.Types.UrlChanged p0

        Evergreen.V1.Types.Started p0 ->
            Evergreen.V2.Types.Started p0

        Evergreen.V1.Types.Ticked p0 ->
            Evergreen.V2.Types.Ticked p0

        Evergreen.V1.Types.Received p0 p1 ->
            Evergreen.V2.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V1.Types.PressedCreateRoom ->
            Evergreen.V2.Types.PressedCreateRoom

        Evergreen.V1.Types.TypedCode p0 ->
            Evergreen.V2.Types.TypedCode p0

        Evergreen.V1.Types.PressedOpenCode ->
            Evergreen.V2.Types.PressedOpenCode

        Evergreen.V1.Types.TypedName p0 ->
            Evergreen.V2.Types.TypedName p0

        Evergreen.V1.Types.PickedCreature p0 ->
            Evergreen.V2.Types.PickedCreature p0

        Evergreen.V1.Types.ShowedOff p0 ->
            Evergreen.V2.Types.ShowedOff p0

        Evergreen.V1.Types.PressedJoin ->
            Evergreen.V2.Types.PressedJoin

        Evergreen.V1.Types.PressedWatch ->
            Evergreen.V2.Types.PressedWatch

        Evergreen.V1.Types.PressedAddPerson ->
            Evergreen.V2.Types.PressedAddPerson

        Evergreen.V1.Types.PressedCancelAdd ->
            Evergreen.V2.Types.PressedCancelAdd

        Evergreen.V1.Types.TypedWord p0 p1 p2 ->
            Evergreen.V2.Types.TypedWord p0 p1 p2

        Evergreen.V1.Types.PressedShare p0 ->
            Evergreen.V2.Types.PressedShare p0

        Evergreen.V1.Types.PressedHost ->
            Evergreen.V2.Types.PressedHost

        Evergreen.V1.Types.PickedHostTab p0 ->
            Evergreen.V2.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V1.Types.PressedPerson p0 ->
            Evergreen.V2.Types.PressedPerson p0

        Evergreen.V1.Types.Asked p0 ->
            Evergreen.V2.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V1.Types.Did p0 ->
            Evergreen.V2.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V1.Types.ChangedMind ->
            Evergreen.V2.Types.ChangedMind


migrate_Types_HostTab : Evergreen.V1.Types.HostTab -> Evergreen.V2.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V1.Types.NowTab ->
            Evergreen.V2.Types.NowTab

        Evergreen.V1.Types.PeopleTab ->
            Evergreen.V2.Types.PeopleTab

        Evergreen.V1.Types.GameTab ->
            Evergreen.V2.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V1.Types.RoomStatus -> Evergreen.V2.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V1.Types.NoRoom ->
            Evergreen.V2.Types.NoRoom

        Evergreen.V1.Types.Opening p0 ->
            Evergreen.V2.Types.Opening p0

        Evergreen.V1.Types.Missing p0 ->
            Evergreen.V2.Types.Missing p0

        Evergreen.V1.Types.InRoom p0 ->
            Evergreen.V2.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V1.Types.MeetingRegulars p0 ->
            Evergreen.V2.Types.MeetingRegulars p0


migrate_Types_ToBackend : Evergreen.V1.Types.ToBackend -> Evergreen.V2.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V1.Types.CreateRoom ->
            Evergreen.V2.Types.CreateRoom

        Evergreen.V1.Types.OpenRoom p0 ->
            Evergreen.V2.Types.OpenRoom p0

        Evergreen.V1.Types.Do p0 p1 ->
            Evergreen.V2.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_ToFrontend : Evergreen.V1.Types.ToFrontend -> Evergreen.V2.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V1.Types.Hello ->
            Evergreen.V2.Types.Hello

        Evergreen.V1.Types.RoomIs p0 ->
            Evergreen.V2.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V1.Types.NoSuchRoom p0 ->
            Evergreen.V2.Types.NoSuchRoom p0
