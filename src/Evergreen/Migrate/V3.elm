module Evergreen.Migrate.V3 exposing (..)

{-| Rooms carry on where they were. Nobody has won yet, words in play aren't
timed until the next one comes up, and word sets start at the first one.
-}

import Dict
import Evergreen.V2.Game
import Evergreen.V2.RoomView
import Evergreen.V2.Things
import Evergreen.V2.ThingsView
import Evergreen.V2.Types
import Evergreen.V3.Game
import Evergreen.V3.RoomView
import Evergreen.V3.Things
import Evergreen.V3.ThingsView
import Evergreen.V3.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe


frontendModel : Evergreen.V2.Types.FrontendModel -> ModelMigration Evergreen.V3.Types.FrontendModel Evergreen.V3.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V2.Types.BackendModel -> ModelMigration Evergreen.V3.Types.BackendModel Evergreen.V3.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V2.Types.FrontendMsg -> MsgMigration Evergreen.V3.Types.FrontendMsg Evergreen.V3.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V2.Types.ToBackend -> MsgMigration Evergreen.V3.Types.ToBackend Evergreen.V3.Types.BackendMsg
toBackend old =
    MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V2.Types.BackendMsg -> MsgMigration Evergreen.V3.Types.BackendMsg Evergreen.V3.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V2.Types.ToFrontend -> MsgMigration Evergreen.V3.Types.ToFrontend Evergreen.V3.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V2.Types.BackendModel -> Evergreen.V3.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V2.Types.FrontendModel -> Evergreen.V3.Types.FrontendModel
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
    , muted = False
    , arrivals = []
    , arrivalFrom = 0
    , finaleFrom = Nothing
    , renaming = Nothing
    }


migrate_Game_Action : Evergreen.V2.Game.Action -> Evergreen.V3.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V2.Game.ChooseMode p0 ->
            Evergreen.V3.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V2.Game.SwitchGame ->
            Evergreen.V3.Game.SwitchGame

        Evergreen.V2.Game.InThings p0 ->
            Evergreen.V3.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V2.Game.Join p0 p1 ->
            Evergreen.V3.Game.Join p0 p1

        Evergreen.V2.Game.Rename p0 p1 ->
            Evergreen.V3.Game.Rename p0 p1

        Evergreen.V2.Game.SetEmblem p0 p1 ->
            Evergreen.V3.Game.SetEmblem p0 p1

        Evergreen.V2.Game.SetWord p0 p1 p2 ->
            Evergreen.V3.Game.SetWord p0 p1 p2

        Evergreen.V2.Game.Finalize p0 ->
            Evergreen.V3.Game.Finalize p0

        Evergreen.V2.Game.Unfinalize p0 ->
            Evergreen.V3.Game.Unfinalize p0

        Evergreen.V2.Game.RemovePlayer p0 ->
            Evergreen.V3.Game.RemovePlayer p0

        Evergreen.V2.Game.MovePlayer p0 p1 ->
            Evergreen.V3.Game.MovePlayer p0 p1

        Evergreen.V2.Game.ShuffleTeams ->
            Evergreen.V3.Game.ShuffleTeams

        Evergreen.V2.Game.SetTeamCount p0 ->
            Evergreen.V3.Game.SetTeamCount p0

        Evergreen.V2.Game.RenameTeam p0 p1 ->
            Evergreen.V3.Game.RenameTeam p0 p1

        Evergreen.V2.Game.SetWordsPerPlayer p0 ->
            Evergreen.V3.Game.SetWordsPerPlayer p0

        Evergreen.V2.Game.StartGame ->
            Evergreen.V3.Game.StartGame

        Evergreen.V2.Game.ClaimClues ->
            Evergreen.V3.Game.ClaimClues

        Evergreen.V2.Game.PickClueGiver p0 ->
            Evergreen.V3.Game.PickClueGiver p0

        Evergreen.V2.Game.ReleaseClues ->
            Evergreen.V3.Game.ReleaseClues

        Evergreen.V2.Game.StartClock ->
            Evergreen.V3.Game.StartClock

        Evergreen.V2.Game.Guessed p0 ->
            Evergreen.V3.Game.Guessed p0

        Evergreen.V2.Game.Skip p0 ->
            Evergreen.V3.Game.Skip p0

        Evergreen.V2.Game.UndoGuess ->
            Evergreen.V3.Game.UndoGuess

        Evergreen.V2.Game.Pause ->
            Evergreen.V3.Game.Pause

        Evergreen.V2.Game.Resume ->
            Evergreen.V3.Game.Resume

        Evergreen.V2.Game.AdjustTime p0 ->
            Evergreen.V3.Game.AdjustTime p0

        Evergreen.V2.Game.EndTurn ->
            Evergreen.V3.Game.EndTurn

        Evergreen.V2.Game.ReopenTurn ->
            Evergreen.V3.Game.ReopenTurn

        Evergreen.V2.Game.CountInPlay ->
            Evergreen.V3.Game.CountInPlay

        Evergreen.V2.Game.TakeBack p0 ->
            Evergreen.V3.Game.TakeBack p0

        Evergreen.V2.Game.SetUpTeam p0 ->
            Evergreen.V3.Game.SetUpTeam p0

        Evergreen.V2.Game.AdjustScore p0 p1 ->
            Evergreen.V3.Game.AdjustScore p0 p1

        Evergreen.V2.Game.NextRound ->
            Evergreen.V3.Game.NextRound

        Evergreen.V2.Game.RestartRound ->
            Evergreen.V3.Game.RestartRound

        Evergreen.V2.Game.Undo ->
            Evergreen.V3.Game.Undo

        Evergreen.V2.Game.BackToLobby ->
            Evergreen.V3.Game.BackToLobby

        Evergreen.V2.Game.PlayAgain ->
            Evergreen.V3.Game.PlayAgain

        Evergreen.V2.Game.MakeHost p0 ->
            Evergreen.V3.Game.MakeHost p0

        Evergreen.V2.Game.BecomeHost ->
            Evergreen.V3.Game.BecomeHost


migrate_Game_Clock : Evergreen.V2.Game.Clock -> Evergreen.V3.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V2.Game.Running p0 ->
            Evergreen.V3.Game.Running p0

        Evergreen.V2.Game.Paused p0 ->
            Evergreen.V3.Game.Paused p0


migrate_Game_Game : Evergreen.V2.Game.Game -> Evergreen.V3.Game.Game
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
    , wordTimes = Dict.empty
    , wordSince = 0
    }


migrate_Game_LastTurn : Evergreen.V2.Game.LastTurn -> Evergreen.V3.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V2.Game.Mode -> Evergreen.V3.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V2.Game.Fishbowl ->
            Evergreen.V3.Game.Fishbowl

        Evergreen.V2.Game.Things ->
            Evergreen.V3.Game.Things


migrate_Game_Phase : Evergreen.V2.Game.Phase -> Evergreen.V3.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V2.Game.Lobby ->
            Evergreen.V3.Game.Lobby

        Evergreen.V2.Game.Playing p0 ->
            Evergreen.V3.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V2.Game.PlayingThings p0 ->
            Evergreen.V3.Game.PlayingThings (p0 |> migrate_Things_Game)


migrate_Game_Player : Evergreen.V2.Game.Player -> Evergreen.V3.Game.Player
migrate_Game_Player old =
    { name = old.name
    , emblem = old.emblem
    , team = old.team
    , session = old.session
    , words = old.words
    , finalized = old.finalized
    , cluesGiven = old.cluesGiven
    , wins = 0
    , shows = 0
    , showedAt = 0
    }


migrate_Game_Room : Evergreen.V2.Game.Room -> Evergreen.V3.Game.Room
migrate_Game_Room old =
    { code = old.code
    , createdAt = old.createdAt
    , mode = old.mode |> migrate_Game_Mode
    , hosts = old.hosts
    , wordsPerPlayer = old.wordsPerPlayer
    , teamNames = old.teamNames
    , teamBehindStarts = False
    , players = old.players |> Dict.map (\_ -> migrate_Game_Player)
    , nextPlayerId = old.nextPlayerId
    , phase = old.phase |> migrate_Game_Phase
    , history = old.history |> List.map migrate_Game_Game
    , seed = old.seed
    , promptsSeen = old.promptsSeen
    }


migrate_Game_Solved : Evergreen.V2.Game.Solved -> Evergreen.V3.Game.Solved
migrate_Game_Solved old =
    { word = old.word
    , team = old.team
    , round = old.round
    , turn = old.turn
    , by = Nothing
    , ms = Nothing
    }


migrate_Game_Stage : Evergreen.V2.Game.Stage -> Evergreen.V3.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V2.Game.Between ->
            Evergreen.V3.Game.Between

        Evergreen.V2.Game.Ready p0 ->
            Evergreen.V3.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V2.Game.Guessing p0 ->
            Evergreen.V3.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V2.Game.RoundBreak p0 ->
            Evergreen.V3.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V2.Game.Over ->
            Evergreen.V3.Game.Over


migrate_Game_Turn : Evergreen.V2.Game.Turn -> Evergreen.V3.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_RoomView_GameView : Evergreen.V2.RoomView.GameView -> Evergreen.V3.RoomView.GameView
migrate_RoomView_GameView old =
    { round = old.round
    , wordsLeft = old.wordsLeft
    , wordsTotal = old.wordsTotal
    , scores = old.scores |> List.map migrate_RoomView_Score
    , upTeam = old.upTeam
    , suggested = old.suggested
    , nextTurnMs = old.nextTurnMs
    , last = old.last
    , awards = []
    , moment = old.moment |> migrate_RoomView_Moment
    }


migrate_RoomView_Moment : Evergreen.V2.RoomView.Moment -> Evergreen.V3.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V2.RoomView.BetweenTurns ->
            Evergreen.V3.RoomView.BetweenTurns

        Evergreen.V2.RoomView.GettingReady p0 ->
            Evergreen.V3.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V2.RoomView.Guessing p0 ->
            Evergreen.V3.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V2.RoomView.BetweenRounds p0 ->
            Evergreen.V3.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V2.RoomView.GameOver ->
            Evergreen.V3.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V2.RoomView.Person -> Evergreen.V3.RoomView.Person
migrate_RoomView_Person old =
    { id = old.id
    , name = old.name
    , emblem = old.emblem
    , team = old.team
    , finalized = old.finalized
    , here = old.here
    , isHost = old.isHost
    , wins = 0
    , shows = 0
    }


migrate_RoomView_RoomView : Evergreen.V2.RoomView.RoomView -> Evergreen.V3.RoomView.RoomView
migrate_RoomView_RoomView old =
    { code = old.code
    , mode = old.mode |> migrate_Game_Mode
    , serverNow = old.serverNow
    , isHost = old.isHost
    , hostHere = old.hostHere
    , wordsPerPlayer = old.wordsPerPlayer
    , teamNames = old.teamNames
    , teamBehindStarts = False
    , wonBefore = False
    , mine = old.mine
    , people = old.people |> List.map migrate_RoomView_Person
    , canUndo = old.canUndo
    , game = old.game |> Maybe.map migrate_RoomView_GameView
    , things = old.things |> Maybe.map migrate_ThingsView_ThingsView
    }


migrate_RoomView_Score : Evergreen.V2.RoomView.Score -> Evergreen.V3.RoomView.Score
migrate_RoomView_Score old =
    { team = old.team
    , rounds = old.rounds
    , corrections = old.corrections
    , total = old.total
    , gained = 0
    }


migrate_RoomView_TurnView : Evergreen.V2.RoomView.TurnView -> Evergreen.V3.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_ThingsView_Moment : Evergreen.V2.ThingsView.Moment -> Evergreen.V3.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V2.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V3.ThingsView.ChoosingPrompt p0

        Evergreen.V2.ThingsView.WritingAnswers p0 ->
            Evergreen.V3.ThingsView.WritingAnswers p0

        Evergreen.V2.ThingsView.ReadingAnswers p0 ->
            Evergreen.V3.ThingsView.ReadingAnswers
                { prompt = p0.prompt
                , total = p0.total
                , left = p0.left
                , answers = p0.answers
                , revealed = Nothing
                }

        Evergreen.V2.ThingsView.GameOver ->
            Evergreen.V3.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V2.ThingsView.ThingsView -> Evergreen.V3.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V2.Things.Action -> Evergreen.V3.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V2.Things.ClaimJudge ->
            Evergreen.V3.Things.ClaimJudge

        Evergreen.V2.Things.ReleaseJudge ->
            Evergreen.V3.Things.ReleaseJudge

        Evergreen.V2.Things.SetJudge p0 ->
            Evergreen.V3.Things.SetJudge p0

        Evergreen.V2.Things.PickPrompt p0 ->
            Evergreen.V3.Things.PickPrompt p0

        Evergreen.V2.Things.OtherPrompts ->
            Evergreen.V3.Things.OtherPrompts

        Evergreen.V2.Things.ChangePrompt ->
            Evergreen.V3.Things.ChangePrompt

        Evergreen.V2.Things.WriteAnswer p0 p1 ->
            Evergreen.V3.Things.WriteAnswer p0 p1

        Evergreen.V2.Things.EditAnswer p0 ->
            Evergreen.V3.Things.EditAnswer p0

        Evergreen.V2.Things.StartReading ->
            Evergreen.V3.Things.StartReading

        Evergreen.V2.Things.Award p0 p1 ->
            Evergreen.V3.Things.Award p0 p1

        Evergreen.V2.Things.NextPrompt ->
            Evergreen.V3.Things.NextPrompt

        Evergreen.V2.Things.AdjustPoints p0 p1 ->
            Evergreen.V3.Things.AdjustPoints p0 p1

        Evergreen.V2.Things.Finish ->
            Evergreen.V3.Things.Finish


migrate_Things_Game : Evergreen.V2.Things.Game -> Evergreen.V3.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Stage : Evergreen.V2.Things.Stage -> Evergreen.V3.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V2.Things.Choosing p0 ->
            Evergreen.V3.Things.Choosing p0

        Evergreen.V2.Things.Writing p0 ->
            Evergreen.V3.Things.Writing p0

        Evergreen.V2.Things.Reading p0 ->
            Evergreen.V3.Things.Reading
                { prompt = p0.prompt
                , answers = p0.answers
                , latest = Nothing
                }

        Evergreen.V2.Things.Over ->
            Evergreen.V3.Things.Over


migrate_Things_State : Evergreen.V2.Things.State -> Evergreen.V3.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_BackendMsg : Evergreen.V2.Types.BackendMsg -> Evergreen.V3.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V2.Types.Connected p0 p1 ->
            Evergreen.V3.Types.Connected p0 p1

        Evergreen.V2.Types.Disconnected p0 p1 ->
            Evergreen.V3.Types.Disconnected p0 p1

        Evergreen.V2.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V3.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V2.Types.CheckedClocks p0 ->
            Evergreen.V3.Types.CheckedClocks p0


migrate_Types_FrontendMsg : Evergreen.V2.Types.FrontendMsg -> Evergreen.V3.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V2.Types.UrlClicked p0 ->
            Evergreen.V3.Types.UrlClicked p0

        Evergreen.V2.Types.UrlChanged p0 ->
            Evergreen.V3.Types.UrlChanged p0

        Evergreen.V2.Types.Started p0 ->
            Evergreen.V3.Types.Started p0

        Evergreen.V2.Types.Ticked p0 ->
            Evergreen.V3.Types.Ticked p0

        Evergreen.V2.Types.Received p0 p1 ->
            Evergreen.V3.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V2.Types.PressedCreateRoom ->
            Evergreen.V3.Types.PressedCreateRoom

        Evergreen.V2.Types.TypedCode p0 ->
            Evergreen.V3.Types.TypedCode p0

        Evergreen.V2.Types.PressedOpenCode ->
            Evergreen.V3.Types.PressedOpenCode

        Evergreen.V2.Types.TypedName p0 ->
            Evergreen.V3.Types.TypedName p0

        Evergreen.V2.Types.PickedCreature p0 ->
            Evergreen.V3.Types.PickedCreature p0

        Evergreen.V2.Types.ShowedOff p0 ->
            Evergreen.V3.Types.ShowedOff p0

        Evergreen.V2.Types.PressedJoin ->
            Evergreen.V3.Types.PressedJoin

        Evergreen.V2.Types.PressedWatch ->
            Evergreen.V3.Types.PressedWatch

        Evergreen.V2.Types.PressedAddPerson ->
            Evergreen.V3.Types.PressedAddPerson

        Evergreen.V2.Types.PressedCancelAdd ->
            Evergreen.V3.Types.PressedCancelAdd

        Evergreen.V2.Types.TypedWord p0 p1 p2 ->
            Evergreen.V3.Types.TypedWord p0 p1 p2

        Evergreen.V2.Types.TypedPrompt p0 ->
            Evergreen.V3.Types.TypedPrompt p0

        Evergreen.V2.Types.TypedAnswer p0 p1 ->
            Evergreen.V3.Types.TypedAnswer p0 p1

        Evergreen.V2.Types.PressedAnswer p0 ->
            Evergreen.V3.Types.PressedAnswer p0

        Evergreen.V2.Types.PressedAnswerCard p0 ->
            Evergreen.V3.Types.PressedAnswerCard p0

        Evergreen.V2.Types.PressedShare p0 ->
            Evergreen.V3.Types.PressedShare p0

        Evergreen.V2.Types.PressedHost ->
            Evergreen.V3.Types.PressedHost

        Evergreen.V2.Types.PickedHostTab p0 ->
            Evergreen.V3.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V2.Types.PressedPerson p0 ->
            Evergreen.V3.Types.PressedPerson p0

        Evergreen.V2.Types.Asked p0 ->
            Evergreen.V3.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V2.Types.Did p0 ->
            Evergreen.V3.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V2.Types.ChangedMind ->
            Evergreen.V3.Types.ChangedMind


migrate_Types_HostTab : Evergreen.V2.Types.HostTab -> Evergreen.V3.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V2.Types.NowTab ->
            Evergreen.V3.Types.NowTab

        Evergreen.V2.Types.PeopleTab ->
            Evergreen.V3.Types.PeopleTab

        Evergreen.V2.Types.GameTab ->
            Evergreen.V3.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V2.Types.RoomStatus -> Evergreen.V3.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V2.Types.NoRoom ->
            Evergreen.V3.Types.NoRoom

        Evergreen.V2.Types.Opening p0 ->
            Evergreen.V3.Types.Opening p0

        Evergreen.V2.Types.Missing p0 ->
            Evergreen.V3.Types.Missing p0

        Evergreen.V2.Types.InRoom p0 ->
            Evergreen.V3.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V2.Types.MeetingRegulars p0 ->
            Evergreen.V3.Types.MeetingRegulars p0


migrate_Types_ToBackend : Evergreen.V2.Types.ToBackend -> Evergreen.V3.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V2.Types.CreateRoom ->
            Evergreen.V3.Types.CreateRoom

        Evergreen.V2.Types.OpenRoom p0 ->
            Evergreen.V3.Types.OpenRoom p0

        Evergreen.V2.Types.Do p0 p1 ->
            Evergreen.V3.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_ToFrontend : Evergreen.V2.Types.ToFrontend -> Evergreen.V3.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V2.Types.Hello ->
            Evergreen.V3.Types.Hello

        Evergreen.V2.Types.RoomIs p0 ->
            Evergreen.V3.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V2.Types.NoSuchRoom p0 ->
            Evergreen.V3.Types.NoSuchRoom p0
