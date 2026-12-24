module Evergreen.Migrate.V6 exposing (..)

{-| Rooms carry on where they were. Everybody has on the hat their creature is
drawn in, and nothing has been stolen yet.
-}

import Dict
import Evergreen.V5.Awards
import Evergreen.V5.Game
import Evergreen.V5.RoomView
import Evergreen.V5.Things
import Evergreen.V5.ThingsView
import Evergreen.V5.Types
import Evergreen.V6.Awards
import Evergreen.V6.Game
import Evergreen.V6.Hats
import Evergreen.V6.RoomView
import Evergreen.V6.Things
import Evergreen.V6.ThingsView
import Evergreen.V6.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe


frontendModel : Evergreen.V5.Types.FrontendModel -> ModelMigration Evergreen.V6.Types.FrontendModel Evergreen.V6.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V5.Types.BackendModel -> ModelMigration Evergreen.V6.Types.BackendModel Evergreen.V6.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V5.Types.FrontendMsg -> MsgMigration Evergreen.V6.Types.FrontendMsg Evergreen.V6.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V5.Types.ToBackend -> MsgMigration Evergreen.V6.Types.ToBackend Evergreen.V6.Types.BackendMsg
toBackend old =
    MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V5.Types.BackendMsg -> MsgMigration Evergreen.V6.Types.BackendMsg Evergreen.V6.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V5.Types.ToFrontend -> MsgMigration Evergreen.V6.Types.ToFrontend Evergreen.V6.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V5.Types.BackendModel -> Evergreen.V6.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V5.Types.FrontendModel -> Evergreen.V6.Types.FrontendModel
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


migrate_Awards_Award : Evergreen.V5.Awards.Award -> Evergreen.V6.Awards.Award
migrate_Awards_Award old =
    { player = old.player
    , title = old.title |> migrate_Awards_Title
    , count = old.count
    , other = old.other
    }


migrate_Awards_Title : Evergreen.V5.Awards.Title -> Evergreen.V6.Awards.Title
migrate_Awards_Title old =
    case old of
        Evergreen.V5.Awards.EvilGenius ->
            Evergreen.V6.Awards.EvilGenius

        Evergreen.V5.Awards.SlowBurn ->
            Evergreen.V6.Awards.SlowBurn

        Evergreen.V5.Awards.BuzzerBeater ->
            Evergreen.V6.Awards.BuzzerBeater

        Evergreen.V5.Awards.PickyEater ->
            Evergreen.V6.Awards.PickyEater

        Evergreen.V5.Awards.OnARoll ->
            Evergreen.V6.Awards.OnARoll

        Evergreen.V5.Awards.TheCloser ->
            Evergreen.V6.Awards.TheCloser

        Evergreen.V5.Awards.QuickCatch ->
            Evergreen.V6.Awards.QuickCatch

        Evergreen.V5.Awards.FastestFins ->
            Evergreen.V6.Awards.FastestFins

        Evergreen.V5.Awards.MindReader ->
            Evergreen.V6.Awards.MindReader

        Evergreen.V5.Awards.SoftTouch ->
            Evergreen.V6.Awards.SoftTouch

        Evergreen.V5.Awards.LikeClockwork ->
            Evergreen.V6.Awards.LikeClockwork

        Evergreen.V5.Awards.CleanPlate ->
            Evergreen.V6.Awards.CleanPlate

        Evergreen.V5.Awards.MostlyHarmless ->
            Evergreen.V6.Awards.MostlyHarmless

        Evergreen.V5.Awards.SecretWeapon ->
            Evergreen.V6.Awards.SecretWeapon

        Evergreen.V5.Awards.PokerFace ->
            Evergreen.V6.Awards.PokerFace

        Evergreen.V5.Awards.Ghost ->
            Evergreen.V6.Awards.Ghost

        Evergreen.V5.Awards.KnowsTooMuch ->
            Evergreen.V6.Awards.KnowsTooMuch

        Evergreen.V5.Awards.OpenBook ->
            Evergreen.V6.Awards.OpenBook

        Evergreen.V5.Awards.HouseholdName ->
            Evergreen.V6.Awards.HouseholdName

        Evergreen.V5.Awards.QuickDraw ->
            Evergreen.V6.Awards.QuickDraw

        Evergreen.V5.Awards.WideNet ->
            Evergreen.V6.Awards.WideNet

        Evergreen.V5.Awards.Bloodhound ->
            Evergreen.V6.Awards.Bloodhound

        Evergreen.V5.Awards.FashionablyLate ->
            Evergreen.V6.Awards.FashionablyLate

        Evergreen.V5.Awards.HereComesTheJudge ->
            Evergreen.V6.Awards.HereComesTheJudge

        Evergreen.V5.Awards.HereForTheSnacks ->
            Evergreen.V6.Awards.HereForTheSnacks

        Evergreen.V5.Awards.ShowPony ->
            Evergreen.V6.Awards.ShowPony

        Evergreen.V5.Awards.NoDrama ->
            Evergreen.V6.Awards.NoDrama


migrate_Game_Action : Evergreen.V5.Game.Action -> Evergreen.V6.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V5.Game.ChooseMode p0 ->
            Evergreen.V6.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V5.Game.SwitchGame ->
            Evergreen.V6.Game.SwitchGame

        Evergreen.V5.Game.InThings p0 ->
            Evergreen.V6.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V5.Game.Join p0 p1 ->
            Evergreen.V6.Game.Join p0 p1

        Evergreen.V5.Game.Rename p0 p1 ->
            Evergreen.V6.Game.Rename p0 p1

        Evergreen.V5.Game.SetEmblem p0 p1 ->
            Evergreen.V6.Game.SetEmblem p0 p1

        Evergreen.V5.Game.SetWord p0 p1 p2 ->
            Evergreen.V6.Game.SetWord p0 p1 p2

        Evergreen.V5.Game.Finalize p0 ->
            Evergreen.V6.Game.Finalize p0

        Evergreen.V5.Game.Unfinalize p0 ->
            Evergreen.V6.Game.Unfinalize p0

        Evergreen.V5.Game.RemovePlayer p0 ->
            Evergreen.V6.Game.RemovePlayer p0

        Evergreen.V5.Game.MovePlayer p0 p1 ->
            Evergreen.V6.Game.MovePlayer p0 p1

        Evergreen.V5.Game.ShuffleTeams ->
            Evergreen.V6.Game.ShuffleTeams

        Evergreen.V5.Game.SetTeamCount p0 ->
            Evergreen.V6.Game.SetTeamCount p0

        Evergreen.V5.Game.RenameTeam p0 p1 ->
            Evergreen.V6.Game.RenameTeam p0 p1

        Evergreen.V5.Game.LetTeamBehindStart p0 ->
            Evergreen.V6.Game.LetTeamBehindStart p0

        Evergreen.V5.Game.ShowOff p0 ->
            Evergreen.V6.Game.ShowOff p0

        Evergreen.V5.Game.SetWordsPerPlayer p0 ->
            Evergreen.V6.Game.SetWordsPerPlayer p0

        Evergreen.V5.Game.StartGame ->
            Evergreen.V6.Game.StartGame

        Evergreen.V5.Game.ClaimClues ->
            Evergreen.V6.Game.ClaimClues

        Evergreen.V5.Game.PickClueGiver p0 ->
            Evergreen.V6.Game.PickClueGiver p0

        Evergreen.V5.Game.ReleaseClues ->
            Evergreen.V6.Game.ReleaseClues

        Evergreen.V5.Game.StartClock ->
            Evergreen.V6.Game.StartClock

        Evergreen.V5.Game.Guessed p0 ->
            Evergreen.V6.Game.Guessed p0

        Evergreen.V5.Game.Skip p0 ->
            Evergreen.V6.Game.Skip p0

        Evergreen.V5.Game.UndoGuess ->
            Evergreen.V6.Game.UndoGuess

        Evergreen.V5.Game.Pause ->
            Evergreen.V6.Game.Pause

        Evergreen.V5.Game.Resume ->
            Evergreen.V6.Game.Resume

        Evergreen.V5.Game.AdjustTime p0 ->
            Evergreen.V6.Game.AdjustTime p0

        Evergreen.V5.Game.EndTurn ->
            Evergreen.V6.Game.EndTurn

        Evergreen.V5.Game.ReopenTurn ->
            Evergreen.V6.Game.ReopenTurn

        Evergreen.V5.Game.CountInPlay ->
            Evergreen.V6.Game.CountInPlay

        Evergreen.V5.Game.TakeBack p0 ->
            Evergreen.V6.Game.TakeBack p0

        Evergreen.V5.Game.SetUpTeam p0 ->
            Evergreen.V6.Game.SetUpTeam p0

        Evergreen.V5.Game.AdjustScore p0 p1 ->
            Evergreen.V6.Game.AdjustScore p0 p1

        Evergreen.V5.Game.NextRound ->
            Evergreen.V6.Game.NextRound

        Evergreen.V5.Game.RestartRound ->
            Evergreen.V6.Game.RestartRound

        Evergreen.V5.Game.Undo ->
            Evergreen.V6.Game.Undo

        Evergreen.V5.Game.BackToLobby ->
            Evergreen.V6.Game.BackToLobby

        Evergreen.V5.Game.PlayAgain ->
            Evergreen.V6.Game.PlayAgain

        Evergreen.V5.Game.MakeHost p0 ->
            Evergreen.V6.Game.MakeHost p0

        Evergreen.V5.Game.BecomeHost ->
            Evergreen.V6.Game.BecomeHost


migrate_Game_Clock : Evergreen.V5.Game.Clock -> Evergreen.V6.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V5.Game.Running p0 ->
            Evergreen.V6.Game.Running p0

        Evergreen.V5.Game.Paused p0 ->
            Evergreen.V6.Game.Paused p0


migrate_Game_Game : Evergreen.V5.Game.Game -> Evergreen.V6.Game.Game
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
    , wordTimes = old.wordTimes
    , wordSince = old.wordSince
    , turnFrom = old.turnFrom
    , skips = old.skips
    }


migrate_Game_LastTurn : Evergreen.V5.Game.LastTurn -> Evergreen.V6.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V5.Game.Mode -> Evergreen.V6.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V5.Game.Fishbowl ->
            Evergreen.V6.Game.Fishbowl

        Evergreen.V5.Game.Things ->
            Evergreen.V6.Game.Things


migrate_Game_Phase : Evergreen.V5.Game.Phase -> Evergreen.V6.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V5.Game.Lobby ->
            Evergreen.V6.Game.Lobby

        Evergreen.V5.Game.Playing p0 ->
            Evergreen.V6.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V5.Game.PlayingThings p0 ->
            Evergreen.V6.Game.PlayingThings (p0 |> migrate_Things_Game)


migrate_Game_Player : Evergreen.V5.Game.Player -> Evergreen.V6.Game.Player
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
    , title = old.title |> Maybe.map migrate_Awards_Title
    , hat = homeOf old.emblem
    , hatAt = 0
    , hatMoves = 0
    , stoleAt = 0
    , robbed = Nothing
    }


migrate_Game_Room : Evergreen.V5.Game.Room -> Evergreen.V6.Game.Room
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
    , theft = Nothing
    , thefts = 0
    }


migrate_Game_Stage : Evergreen.V5.Game.Stage -> Evergreen.V6.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V5.Game.Between ->
            Evergreen.V6.Game.Between

        Evergreen.V5.Game.Ready p0 ->
            Evergreen.V6.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V5.Game.Guessing p0 ->
            Evergreen.V6.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V5.Game.RoundBreak p0 ->
            Evergreen.V6.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V5.Game.Over ->
            Evergreen.V6.Game.Over


migrate_Game_Turn : Evergreen.V5.Game.Turn -> Evergreen.V6.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_RoomView_GameView : Evergreen.V5.RoomView.GameView -> Evergreen.V6.RoomView.GameView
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


migrate_RoomView_Mine : Evergreen.V5.RoomView.Mine -> Evergreen.V6.RoomView.Mine
migrate_RoomView_Mine old =
    { id = old.id
    , name = old.name
    , emblem = old.emblem
    , hat = homeOf old.emblem
    , words = old.words
    , finalized = old.finalized
    , stoleAt = 0
    , robbed = Nothing
    }


migrate_RoomView_Moment : Evergreen.V5.RoomView.Moment -> Evergreen.V6.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V5.RoomView.BetweenTurns ->
            Evergreen.V6.RoomView.BetweenTurns

        Evergreen.V5.RoomView.GettingReady p0 ->
            Evergreen.V6.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V5.RoomView.Guessing p0 ->
            Evergreen.V6.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V5.RoomView.BetweenRounds p0 ->
            Evergreen.V6.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V5.RoomView.GameOver ->
            Evergreen.V6.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V5.RoomView.Person -> Evergreen.V6.RoomView.Person
migrate_RoomView_Person old =
    { id = old.id
    , name = old.name
    , emblem = old.emblem
    , hat = homeOf old.emblem
    , hatIsNews = False
    , hatMoves = 0
    , team = old.team
    , finalized = old.finalized
    , here = old.here
    , isHost = old.isHost
    , wins = old.wins
    , shows = old.shows
    , title = old.title |> Maybe.map migrate_Awards_Title
    }


migrate_RoomView_RoomView : Evergreen.V5.RoomView.RoomView -> Evergreen.V6.RoomView.RoomView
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
    , theft = Nothing
    , thefts = 0
    , awards = old.awards |> List.map migrate_Awards_Award
    , game = old.game |> Maybe.map migrate_RoomView_GameView
    , things = old.things |> Maybe.map migrate_ThingsView_ThingsView
    }


migrate_RoomView_TurnView : Evergreen.V5.RoomView.TurnView -> Evergreen.V6.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_ThingsView_Moment : Evergreen.V5.ThingsView.Moment -> Evergreen.V6.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V5.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V6.ThingsView.ChoosingPrompt p0

        Evergreen.V5.ThingsView.WritingAnswers p0 ->
            Evergreen.V6.ThingsView.WritingAnswers p0

        Evergreen.V5.ThingsView.ReadingAnswers p0 ->
            Evergreen.V6.ThingsView.ReadingAnswers p0

        Evergreen.V5.ThingsView.GameOver ->
            Evergreen.V6.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V5.ThingsView.ThingsView -> Evergreen.V6.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V5.Things.Action -> Evergreen.V6.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V5.Things.ClaimJudge ->
            Evergreen.V6.Things.ClaimJudge

        Evergreen.V5.Things.ReleaseJudge ->
            Evergreen.V6.Things.ReleaseJudge

        Evergreen.V5.Things.SetJudge p0 ->
            Evergreen.V6.Things.SetJudge p0

        Evergreen.V5.Things.PickPrompt p0 ->
            Evergreen.V6.Things.PickPrompt p0

        Evergreen.V5.Things.OtherPrompts ->
            Evergreen.V6.Things.OtherPrompts

        Evergreen.V5.Things.ChangePrompt ->
            Evergreen.V6.Things.ChangePrompt

        Evergreen.V5.Things.WriteAnswer p0 p1 ->
            Evergreen.V6.Things.WriteAnswer p0 p1

        Evergreen.V5.Things.EditAnswer p0 ->
            Evergreen.V6.Things.EditAnswer p0

        Evergreen.V5.Things.StartReading ->
            Evergreen.V6.Things.StartReading

        Evergreen.V5.Things.Award p0 p1 ->
            Evergreen.V6.Things.Award p0 p1

        Evergreen.V5.Things.NextPrompt ->
            Evergreen.V6.Things.NextPrompt

        Evergreen.V5.Things.AdjustPoints p0 p1 ->
            Evergreen.V6.Things.AdjustPoints p0 p1

        Evergreen.V5.Things.Finish ->
            Evergreen.V6.Things.Finish


migrate_Things_Game : Evergreen.V5.Things.Game -> Evergreen.V6.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Stage : Evergreen.V5.Things.Stage -> Evergreen.V6.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V5.Things.Choosing p0 ->
            Evergreen.V6.Things.Choosing p0

        Evergreen.V5.Things.Writing p0 ->
            Evergreen.V6.Things.Writing p0

        Evergreen.V5.Things.Reading p0 ->
            Evergreen.V6.Things.Reading p0

        Evergreen.V5.Things.Over ->
            Evergreen.V6.Things.Over


migrate_Things_State : Evergreen.V5.Things.State -> Evergreen.V6.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = old.log
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_BackendMsg : Evergreen.V5.Types.BackendMsg -> Evergreen.V6.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V5.Types.Connected p0 p1 ->
            Evergreen.V6.Types.Connected p0 p1

        Evergreen.V5.Types.Disconnected p0 p1 ->
            Evergreen.V6.Types.Disconnected p0 p1

        Evergreen.V5.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V6.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V5.Types.CheckedClocks p0 ->
            Evergreen.V6.Types.CheckedClocks p0


migrate_Types_FrontendMsg : Evergreen.V5.Types.FrontendMsg -> Evergreen.V6.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V5.Types.UrlClicked p0 ->
            Evergreen.V6.Types.UrlClicked p0

        Evergreen.V5.Types.UrlChanged p0 ->
            Evergreen.V6.Types.UrlChanged p0

        Evergreen.V5.Types.Started p0 ->
            Evergreen.V6.Types.Started p0

        Evergreen.V5.Types.Ticked p0 ->
            Evergreen.V6.Types.Ticked p0

        Evergreen.V5.Types.Received p0 p1 ->
            Evergreen.V6.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V5.Types.PressedCreateRoom ->
            Evergreen.V6.Types.PressedCreateRoom

        Evergreen.V5.Types.TypedCode p0 ->
            Evergreen.V6.Types.TypedCode p0

        Evergreen.V5.Types.PressedOpenCode ->
            Evergreen.V6.Types.PressedOpenCode

        Evergreen.V5.Types.TypedName p0 ->
            Evergreen.V6.Types.TypedName p0

        Evergreen.V5.Types.PickedCreature p0 ->
            Evergreen.V6.Types.PickedCreature p0

        Evergreen.V5.Types.ShowedOff p0 ->
            Evergreen.V6.Types.ShowedOff p0

        Evergreen.V5.Types.PressedJoin ->
            Evergreen.V6.Types.PressedJoin

        Evergreen.V5.Types.PressedWatch ->
            Evergreen.V6.Types.PressedWatch

        Evergreen.V5.Types.PressedAddPerson ->
            Evergreen.V6.Types.PressedAddPerson

        Evergreen.V5.Types.PressedCancelAdd ->
            Evergreen.V6.Types.PressedCancelAdd

        Evergreen.V5.Types.TypedWord p0 p1 p2 ->
            Evergreen.V6.Types.TypedWord p0 p1 p2

        Evergreen.V5.Types.TypedPrompt p0 ->
            Evergreen.V6.Types.TypedPrompt p0

        Evergreen.V5.Types.TypedAnswer p0 p1 ->
            Evergreen.V6.Types.TypedAnswer p0 p1

        Evergreen.V5.Types.PressedAnswer p0 ->
            Evergreen.V6.Types.PressedAnswer p0

        Evergreen.V5.Types.PressedAnswerCard p0 ->
            Evergreen.V6.Types.PressedAnswerCard p0

        Evergreen.V5.Types.PressedShare p0 ->
            Evergreen.V6.Types.PressedShare p0

        Evergreen.V5.Types.PressedMute ->
            Evergreen.V6.Types.PressedMute

        Evergreen.V5.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V6.Types.PressedRenameTeam p0 p1

        Evergreen.V5.Types.TypedTeamName p0 ->
            Evergreen.V6.Types.TypedTeamName p0

        Evergreen.V5.Types.PressedSaveTeamName ->
            Evergreen.V6.Types.PressedSaveTeamName

        Evergreen.V5.Types.PressedHost ->
            Evergreen.V6.Types.PressedHost

        Evergreen.V5.Types.PickedHostTab p0 ->
            Evergreen.V6.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V5.Types.PressedPerson p0 ->
            Evergreen.V6.Types.PressedPerson p0

        Evergreen.V5.Types.Asked p0 ->
            Evergreen.V6.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V5.Types.Did p0 ->
            Evergreen.V6.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V5.Types.ChangedMind ->
            Evergreen.V6.Types.ChangedMind

        Evergreen.V5.Types.PressedSkipTitles ->
            Evergreen.V6.Types.PressedSkipTitles


migrate_Types_HostTab : Evergreen.V5.Types.HostTab -> Evergreen.V6.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V5.Types.NowTab ->
            Evergreen.V6.Types.NowTab

        Evergreen.V5.Types.PeopleTab ->
            Evergreen.V6.Types.PeopleTab

        Evergreen.V5.Types.GameTab ->
            Evergreen.V6.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V5.Types.RoomStatus -> Evergreen.V6.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V5.Types.NoRoom ->
            Evergreen.V6.Types.NoRoom

        Evergreen.V5.Types.Opening p0 ->
            Evergreen.V6.Types.Opening p0

        Evergreen.V5.Types.Missing p0 ->
            Evergreen.V6.Types.Missing p0

        Evergreen.V5.Types.InRoom p0 ->
            Evergreen.V6.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V5.Types.MeetingRegulars p0 ->
            Evergreen.V6.Types.MeetingRegulars p0


migrate_Types_ToBackend : Evergreen.V5.Types.ToBackend -> Evergreen.V6.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V5.Types.CreateRoom ->
            Evergreen.V6.Types.CreateRoom

        Evergreen.V5.Types.OpenRoom p0 ->
            Evergreen.V6.Types.OpenRoom p0

        Evergreen.V5.Types.Do p0 p1 ->
            Evergreen.V6.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_ToFrontend : Evergreen.V5.Types.ToFrontend -> Evergreen.V6.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V5.Types.Hello ->
            Evergreen.V6.Types.Hello

        Evergreen.V5.Types.RoomIs p0 ->
            Evergreen.V6.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V5.Types.NoSuchRoom p0 ->
            Evergreen.V6.Types.NoSuchRoom p0


{-| The hats creatures were drawn in before they could be stolen.
-}
homeOf : Int -> Maybe Evergreen.V6.Hats.Hat
homeOf emblem =
    case emblem of
        1 ->
            Just Evergreen.V6.Hats.Bowler

        2 ->
            Just Evergreen.V6.Hats.Beret

        4 ->
            Just Evergreen.V6.Hats.Stetson

        5 ->
            Just Evergreen.V6.Hats.FlatCap

        7 ->
            Just Evergreen.V6.Hats.Beanie

        12 ->
            Just Evergreen.V6.Hats.CaptainsCap

        16 ->
            Just Evergreen.V6.Hats.SantaHat

        17 ->
            Just Evergreen.V6.Hats.SantaHat

        18 ->
            Just Evergreen.V6.Hats.SantaHat

        _ ->
            Nothing
