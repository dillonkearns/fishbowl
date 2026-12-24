module Evergreen.Migrate.V5 exposing (..)

{-| Rooms carry on where they were. Nobody has a title yet. A game that is under
way when this goes live gets its titles from what happens after that.
-}

import Dict
import Evergreen.V3.Game
import Evergreen.V3.RoomView
import Evergreen.V3.Things
import Evergreen.V3.ThingsView
import Evergreen.V3.Types
import Evergreen.V5.Game
import Evergreen.V5.RoomView
import Evergreen.V5.Things
import Evergreen.V5.ThingsView
import Evergreen.V5.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe


frontendModel : Evergreen.V3.Types.FrontendModel -> ModelMigration Evergreen.V5.Types.FrontendModel Evergreen.V5.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V3.Types.BackendModel -> ModelMigration Evergreen.V5.Types.BackendModel Evergreen.V5.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V3.Types.FrontendMsg -> MsgMigration Evergreen.V5.Types.FrontendMsg Evergreen.V5.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V3.Types.ToBackend -> MsgMigration Evergreen.V5.Types.ToBackend Evergreen.V5.Types.BackendMsg
toBackend old =
    MsgUnchanged


backendMsg : Evergreen.V3.Types.BackendMsg -> MsgMigration Evergreen.V5.Types.BackendMsg Evergreen.V5.Types.BackendMsg
backendMsg old =
    MsgUnchanged


toFrontend : Evergreen.V3.Types.ToFrontend -> MsgMigration Evergreen.V5.Types.ToFrontend Evergreen.V5.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V3.Types.BackendModel -> Evergreen.V5.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V3.Types.FrontendModel -> Evergreen.V5.Types.FrontendModel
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
    , finaleFrom = old.finaleFrom
    , renaming = old.renaming
    }


migrate_Game_Action : Evergreen.V3.Game.Action -> Evergreen.V5.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V3.Game.ChooseMode p0 ->
            Evergreen.V5.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V3.Game.SwitchGame ->
            Evergreen.V5.Game.SwitchGame

        Evergreen.V3.Game.InThings p0 ->
            Evergreen.V5.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V3.Game.Join p0 p1 ->
            Evergreen.V5.Game.Join p0 p1

        Evergreen.V3.Game.Rename p0 p1 ->
            Evergreen.V5.Game.Rename p0 p1

        Evergreen.V3.Game.SetEmblem p0 p1 ->
            Evergreen.V5.Game.SetEmblem p0 p1

        Evergreen.V3.Game.SetWord p0 p1 p2 ->
            Evergreen.V5.Game.SetWord p0 p1 p2

        Evergreen.V3.Game.Finalize p0 ->
            Evergreen.V5.Game.Finalize p0

        Evergreen.V3.Game.Unfinalize p0 ->
            Evergreen.V5.Game.Unfinalize p0

        Evergreen.V3.Game.RemovePlayer p0 ->
            Evergreen.V5.Game.RemovePlayer p0

        Evergreen.V3.Game.MovePlayer p0 p1 ->
            Evergreen.V5.Game.MovePlayer p0 p1

        Evergreen.V3.Game.ShuffleTeams ->
            Evergreen.V5.Game.ShuffleTeams

        Evergreen.V3.Game.SetTeamCount p0 ->
            Evergreen.V5.Game.SetTeamCount p0

        Evergreen.V3.Game.RenameTeam p0 p1 ->
            Evergreen.V5.Game.RenameTeam p0 p1

        Evergreen.V3.Game.LetTeamBehindStart p0 ->
            Evergreen.V5.Game.LetTeamBehindStart p0

        Evergreen.V3.Game.ShowOff p0 ->
            Evergreen.V5.Game.ShowOff p0

        Evergreen.V3.Game.SetWordsPerPlayer p0 ->
            Evergreen.V5.Game.SetWordsPerPlayer p0

        Evergreen.V3.Game.StartGame ->
            Evergreen.V5.Game.StartGame

        Evergreen.V3.Game.ClaimClues ->
            Evergreen.V5.Game.ClaimClues

        Evergreen.V3.Game.PickClueGiver p0 ->
            Evergreen.V5.Game.PickClueGiver p0

        Evergreen.V3.Game.ReleaseClues ->
            Evergreen.V5.Game.ReleaseClues

        Evergreen.V3.Game.StartClock ->
            Evergreen.V5.Game.StartClock

        Evergreen.V3.Game.Guessed p0 ->
            Evergreen.V5.Game.Guessed p0

        Evergreen.V3.Game.Skip p0 ->
            Evergreen.V5.Game.Skip p0

        Evergreen.V3.Game.UndoGuess ->
            Evergreen.V5.Game.UndoGuess

        Evergreen.V3.Game.Pause ->
            Evergreen.V5.Game.Pause

        Evergreen.V3.Game.Resume ->
            Evergreen.V5.Game.Resume

        Evergreen.V3.Game.AdjustTime p0 ->
            Evergreen.V5.Game.AdjustTime p0

        Evergreen.V3.Game.EndTurn ->
            Evergreen.V5.Game.EndTurn

        Evergreen.V3.Game.ReopenTurn ->
            Evergreen.V5.Game.ReopenTurn

        Evergreen.V3.Game.CountInPlay ->
            Evergreen.V5.Game.CountInPlay

        Evergreen.V3.Game.TakeBack p0 ->
            Evergreen.V5.Game.TakeBack p0

        Evergreen.V3.Game.SetUpTeam p0 ->
            Evergreen.V5.Game.SetUpTeam p0

        Evergreen.V3.Game.AdjustScore p0 p1 ->
            Evergreen.V5.Game.AdjustScore p0 p1

        Evergreen.V3.Game.NextRound ->
            Evergreen.V5.Game.NextRound

        Evergreen.V3.Game.RestartRound ->
            Evergreen.V5.Game.RestartRound

        Evergreen.V3.Game.Undo ->
            Evergreen.V5.Game.Undo

        Evergreen.V3.Game.BackToLobby ->
            Evergreen.V5.Game.BackToLobby

        Evergreen.V3.Game.PlayAgain ->
            Evergreen.V5.Game.PlayAgain

        Evergreen.V3.Game.MakeHost p0 ->
            Evergreen.V5.Game.MakeHost p0

        Evergreen.V3.Game.BecomeHost ->
            Evergreen.V5.Game.BecomeHost


migrate_Game_Clock : Evergreen.V3.Game.Clock -> Evergreen.V5.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V3.Game.Running p0 ->
            Evergreen.V5.Game.Running p0

        Evergreen.V3.Game.Paused p0 ->
            Evergreen.V5.Game.Paused p0


migrate_Game_Game : Evergreen.V3.Game.Game -> Evergreen.V5.Game.Game
migrate_Game_Game old =
    { round = old.round
    , words = old.words
    , bowl = old.bowl
    , solved = old.solved |> List.map migrate_Game_Solved
    , adjustments = old.adjustments
    , upTeam = old.upTeam
    , nextTurnMs = old.nextTurnMs
    , turnCount = old.turnCount
    , lastTurn = old.lastTurn |> Maybe.map migrate_Game_LastTurn
    , stage = old.stage |> migrate_Game_Stage
    , wordTimes = old.wordTimes
    , wordSince = old.wordSince
    , turnFrom = 60000
    , skips = Dict.empty
    }


migrate_Game_LastTurn : Evergreen.V3.Game.LastTurn -> Evergreen.V5.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V3.Game.Mode -> Evergreen.V5.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V3.Game.Fishbowl ->
            Evergreen.V5.Game.Fishbowl

        Evergreen.V3.Game.Things ->
            Evergreen.V5.Game.Things


migrate_Game_Phase : Evergreen.V3.Game.Phase -> Evergreen.V5.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V3.Game.Lobby ->
            Evergreen.V5.Game.Lobby

        Evergreen.V3.Game.Playing p0 ->
            Evergreen.V5.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V3.Game.PlayingThings p0 ->
            Evergreen.V5.Game.PlayingThings (p0 |> migrate_Things_Game)


migrate_Game_Player : Evergreen.V3.Game.Player -> Evergreen.V5.Game.Player
migrate_Game_Player old =
    { name = old.name
    , emblem = old.emblem
    , team = old.team
    , session = old.session
    , words = old.words
    , finalized = old.finalized
    , cluesGiven = old.cluesGiven
    , wins = old.wins
    , shows = old.shows
    , showedAt = old.showedAt
    , title = Nothing
    }


migrate_Game_Room : Evergreen.V3.Game.Room -> Evergreen.V5.Game.Room
migrate_Game_Room old =
    { code = old.code
    , createdAt = old.createdAt
    , mode = old.mode |> migrate_Game_Mode
    , hosts = old.hosts
    , wordsPerPlayer = old.wordsPerPlayer
    , wordSet = 1
    , teamNames = old.teamNames
    , teamBehindStarts = old.teamBehindStarts
    , players = old.players |> Dict.map (\_ -> migrate_Game_Player)
    , nextPlayerId = old.nextPlayerId
    , phase = old.phase |> migrate_Game_Phase
    , history = old.history |> List.map migrate_Game_Game
    , seed = old.seed
    , promptsSeen = old.promptsSeen
    }


migrate_Game_Solved : Evergreen.V3.Game.Solved -> Evergreen.V5.Game.Solved
migrate_Game_Solved old =
    { word = old.word
    , team = old.team
    , round = old.round
    , turn = old.turn
    , by = old.by
    , ms = old.ms
    , into = Nothing
    , left = Nothing
    }


migrate_Game_Stage : Evergreen.V3.Game.Stage -> Evergreen.V5.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V3.Game.Between ->
            Evergreen.V5.Game.Between

        Evergreen.V3.Game.Ready p0 ->
            Evergreen.V5.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V3.Game.Guessing p0 ->
            Evergreen.V5.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V3.Game.RoundBreak p0 ->
            Evergreen.V5.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V3.Game.Over ->
            Evergreen.V5.Game.Over


migrate_Game_Turn : Evergreen.V3.Game.Turn -> Evergreen.V5.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_RoomView_GameView : Evergreen.V3.RoomView.GameView -> Evergreen.V5.RoomView.GameView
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


migrate_RoomView_Moment : Evergreen.V3.RoomView.Moment -> Evergreen.V5.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V3.RoomView.BetweenTurns ->
            Evergreen.V5.RoomView.BetweenTurns

        Evergreen.V3.RoomView.GettingReady p0 ->
            Evergreen.V5.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V3.RoomView.Guessing p0 ->
            Evergreen.V5.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V3.RoomView.BetweenRounds p0 ->
            Evergreen.V5.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V3.RoomView.GameOver ->
            Evergreen.V5.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V3.RoomView.Person -> Evergreen.V5.RoomView.Person
migrate_RoomView_Person old =
    { id = old.id
    , name = old.name
    , emblem = old.emblem
    , team = old.team
    , finalized = old.finalized
    , here = old.here
    , isHost = old.isHost
    , wins = old.wins
    , shows = old.shows
    , title = Nothing
    }


migrate_RoomView_RoomView : Evergreen.V3.RoomView.RoomView -> Evergreen.V5.RoomView.RoomView
migrate_RoomView_RoomView old =
    { code = old.code
    , mode = old.mode |> migrate_Game_Mode
    , serverNow = old.serverNow
    , isHost = old.isHost
    , hostHere = old.hostHere
    , wordsPerPlayer = old.wordsPerPlayer
    , wordSet = 1
    , teamNames = old.teamNames
    , teamBehindStarts = old.teamBehindStarts
    , wonBefore = old.wonBefore
    , mine = old.mine
    , people = old.people |> List.map migrate_RoomView_Person
    , canUndo = old.canUndo
    , awards = []
    , game = old.game |> Maybe.map migrate_RoomView_GameView
    , things = old.things |> Maybe.map migrate_ThingsView_ThingsView
    }


migrate_RoomView_TurnView : Evergreen.V3.RoomView.TurnView -> Evergreen.V5.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_ThingsView_Moment : Evergreen.V3.ThingsView.Moment -> Evergreen.V5.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V3.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V5.ThingsView.ChoosingPrompt p0

        Evergreen.V3.ThingsView.WritingAnswers p0 ->
            Evergreen.V5.ThingsView.WritingAnswers p0

        Evergreen.V3.ThingsView.ReadingAnswers p0 ->
            Evergreen.V5.ThingsView.ReadingAnswers p0

        Evergreen.V3.ThingsView.GameOver ->
            Evergreen.V5.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V3.ThingsView.ThingsView -> Evergreen.V5.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V3.Things.Action -> Evergreen.V5.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V3.Things.ClaimJudge ->
            Evergreen.V5.Things.ClaimJudge

        Evergreen.V3.Things.ReleaseJudge ->
            Evergreen.V5.Things.ReleaseJudge

        Evergreen.V3.Things.SetJudge p0 ->
            Evergreen.V5.Things.SetJudge p0

        Evergreen.V3.Things.PickPrompt p0 ->
            Evergreen.V5.Things.PickPrompt p0

        Evergreen.V3.Things.OtherPrompts ->
            Evergreen.V5.Things.OtherPrompts

        Evergreen.V3.Things.ChangePrompt ->
            Evergreen.V5.Things.ChangePrompt

        Evergreen.V3.Things.WriteAnswer p0 p1 ->
            Evergreen.V5.Things.WriteAnswer p0 p1

        Evergreen.V3.Things.EditAnswer p0 ->
            Evergreen.V5.Things.EditAnswer p0

        Evergreen.V3.Things.StartReading ->
            Evergreen.V5.Things.StartReading

        Evergreen.V3.Things.Award p0 p1 ->
            Evergreen.V5.Things.Award p0 p1

        Evergreen.V3.Things.NextPrompt ->
            Evergreen.V5.Things.NextPrompt

        Evergreen.V3.Things.AdjustPoints p0 p1 ->
            Evergreen.V5.Things.AdjustPoints p0 p1

        Evergreen.V3.Things.Finish ->
            Evergreen.V5.Things.Finish


migrate_Things_Game : Evergreen.V3.Things.Game -> Evergreen.V5.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Stage : Evergreen.V3.Things.Stage -> Evergreen.V5.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V3.Things.Choosing p0 ->
            Evergreen.V5.Things.Choosing p0

        Evergreen.V3.Things.Writing p0 ->
            Evergreen.V5.Things.Writing p0

        Evergreen.V3.Things.Reading p0 ->
            Evergreen.V5.Things.Reading p0

        Evergreen.V3.Things.Over ->
            Evergreen.V5.Things.Over


migrate_Things_State : Evergreen.V3.Things.State -> Evergreen.V5.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = []
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_FrontendMsg : Evergreen.V3.Types.FrontendMsg -> Evergreen.V5.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V3.Types.UrlClicked p0 ->
            Evergreen.V5.Types.UrlClicked p0

        Evergreen.V3.Types.UrlChanged p0 ->
            Evergreen.V5.Types.UrlChanged p0

        Evergreen.V3.Types.Started p0 ->
            Evergreen.V5.Types.Started p0

        Evergreen.V3.Types.Ticked p0 ->
            Evergreen.V5.Types.Ticked p0

        Evergreen.V3.Types.Received p0 p1 ->
            Evergreen.V5.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V3.Types.PressedCreateRoom ->
            Evergreen.V5.Types.PressedCreateRoom

        Evergreen.V3.Types.TypedCode p0 ->
            Evergreen.V5.Types.TypedCode p0

        Evergreen.V3.Types.PressedOpenCode ->
            Evergreen.V5.Types.PressedOpenCode

        Evergreen.V3.Types.TypedName p0 ->
            Evergreen.V5.Types.TypedName p0

        Evergreen.V3.Types.PickedCreature p0 ->
            Evergreen.V5.Types.PickedCreature p0

        Evergreen.V3.Types.ShowedOff p0 ->
            Evergreen.V5.Types.ShowedOff p0

        Evergreen.V3.Types.PressedJoin ->
            Evergreen.V5.Types.PressedJoin

        Evergreen.V3.Types.PressedWatch ->
            Evergreen.V5.Types.PressedWatch

        Evergreen.V3.Types.PressedAddPerson ->
            Evergreen.V5.Types.PressedAddPerson

        Evergreen.V3.Types.PressedCancelAdd ->
            Evergreen.V5.Types.PressedCancelAdd

        Evergreen.V3.Types.TypedWord p0 p1 p2 ->
            Evergreen.V5.Types.TypedWord p0 p1 p2

        Evergreen.V3.Types.TypedPrompt p0 ->
            Evergreen.V5.Types.TypedPrompt p0

        Evergreen.V3.Types.TypedAnswer p0 p1 ->
            Evergreen.V5.Types.TypedAnswer p0 p1

        Evergreen.V3.Types.PressedAnswer p0 ->
            Evergreen.V5.Types.PressedAnswer p0

        Evergreen.V3.Types.PressedAnswerCard p0 ->
            Evergreen.V5.Types.PressedAnswerCard p0

        Evergreen.V3.Types.PressedShare p0 ->
            Evergreen.V5.Types.PressedShare p0

        Evergreen.V3.Types.PressedMute ->
            Evergreen.V5.Types.PressedMute

        Evergreen.V3.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V5.Types.PressedRenameTeam p0 p1

        Evergreen.V3.Types.TypedTeamName p0 ->
            Evergreen.V5.Types.TypedTeamName p0

        Evergreen.V3.Types.PressedSaveTeamName ->
            Evergreen.V5.Types.PressedSaveTeamName

        Evergreen.V3.Types.PressedHost ->
            Evergreen.V5.Types.PressedHost

        Evergreen.V3.Types.PickedHostTab p0 ->
            Evergreen.V5.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V3.Types.PressedPerson p0 ->
            Evergreen.V5.Types.PressedPerson p0

        Evergreen.V3.Types.Asked p0 ->
            Evergreen.V5.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V3.Types.Did p0 ->
            Evergreen.V5.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V3.Types.ChangedMind ->
            Evergreen.V5.Types.ChangedMind


migrate_Types_HostTab : Evergreen.V3.Types.HostTab -> Evergreen.V5.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V3.Types.NowTab ->
            Evergreen.V5.Types.NowTab

        Evergreen.V3.Types.PeopleTab ->
            Evergreen.V5.Types.PeopleTab

        Evergreen.V3.Types.GameTab ->
            Evergreen.V5.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V3.Types.RoomStatus -> Evergreen.V5.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V3.Types.NoRoom ->
            Evergreen.V5.Types.NoRoom

        Evergreen.V3.Types.Opening p0 ->
            Evergreen.V5.Types.Opening p0

        Evergreen.V3.Types.Missing p0 ->
            Evergreen.V5.Types.Missing p0

        Evergreen.V3.Types.InRoom p0 ->
            Evergreen.V5.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V3.Types.MeetingRegulars p0 ->
            Evergreen.V5.Types.MeetingRegulars p0


migrate_Types_ToFrontend : Evergreen.V3.Types.ToFrontend -> Evergreen.V5.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V3.Types.Hello ->
            Evergreen.V5.Types.Hello

        Evergreen.V3.Types.RoomIs p0 ->
            Evergreen.V5.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V3.Types.NoSuchRoom p0 ->
            Evergreen.V5.Types.NoSuchRoom p0
