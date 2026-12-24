module Evergreen.Migrate.V7 exposing (..)

{-| Rooms carry on where they were. Nobody has picked who goes next yet, so it
falls to whoever on the team has given clues the fewest times. The rest of what's
new only matters on a phone's screen, and the next room update fills it in.
-}

import Dict
import Evergreen.V6.Awards
import Evergreen.V6.Game
import Evergreen.V6.Hats
import Evergreen.V6.RoomView
import Evergreen.V6.Things
import Evergreen.V6.ThingsView
import Evergreen.V6.Types
import Evergreen.V7.Awards
import Evergreen.V7.Game
import Evergreen.V7.Hats
import Evergreen.V7.RoomView
import Evergreen.V7.Things
import Evergreen.V7.ThingsView
import Evergreen.V7.Types
import Lamdera.Migrations exposing (..)
import List
import Maybe


frontendModel : Evergreen.V6.Types.FrontendModel -> ModelMigration Evergreen.V7.Types.FrontendModel Evergreen.V7.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V6.Types.BackendModel -> ModelMigration Evergreen.V7.Types.BackendModel Evergreen.V7.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V6.Types.FrontendMsg -> MsgMigration Evergreen.V7.Types.FrontendMsg Evergreen.V7.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V6.Types.ToBackend -> MsgMigration Evergreen.V7.Types.ToBackend Evergreen.V7.Types.BackendMsg
toBackend old =
    MsgUnchanged


backendMsg : Evergreen.V6.Types.BackendMsg -> MsgMigration Evergreen.V7.Types.BackendMsg Evergreen.V7.Types.BackendMsg
backendMsg old =
    MsgUnchanged


toFrontend : Evergreen.V6.Types.ToFrontend -> MsgMigration Evergreen.V7.Types.ToFrontend Evergreen.V7.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V6.Types.BackendModel -> Evergreen.V7.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V6.Types.FrontendModel -> Evergreen.V7.Types.FrontendModel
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
    , audience = []
    , finaleFrom = old.finaleFrom
    , renaming = old.renaming
    }


migrate_Awards_Award : Evergreen.V6.Awards.Award -> Evergreen.V7.Awards.Award
migrate_Awards_Award old =
    { player = old.player
    , title = old.title |> migrate_Awards_Title
    , count = old.count
    , other = old.other
    , word = Nothing
    }


migrate_Awards_Title : Evergreen.V6.Awards.Title -> Evergreen.V7.Awards.Title
migrate_Awards_Title old =
    case old of
        Evergreen.V6.Awards.EvilGenius ->
            Evergreen.V7.Awards.EvilGenius

        Evergreen.V6.Awards.SlowBurn ->
            Evergreen.V7.Awards.SlowBurn

        Evergreen.V6.Awards.BuzzerBeater ->
            Evergreen.V7.Awards.BuzzerBeater

        Evergreen.V6.Awards.PickyEater ->
            Evergreen.V7.Awards.PickyEater

        Evergreen.V6.Awards.OnARoll ->
            Evergreen.V7.Awards.OnARoll

        Evergreen.V6.Awards.TheCloser ->
            Evergreen.V7.Awards.TheCloser

        Evergreen.V6.Awards.QuickCatch ->
            Evergreen.V7.Awards.QuickCatch

        Evergreen.V6.Awards.FastestFins ->
            Evergreen.V7.Awards.FastestFins

        Evergreen.V6.Awards.MindReader ->
            Evergreen.V7.Awards.MindReader

        Evergreen.V6.Awards.SoftTouch ->
            Evergreen.V7.Awards.SoftTouch

        Evergreen.V6.Awards.LikeClockwork ->
            Evergreen.V7.Awards.LikeClockwork

        Evergreen.V6.Awards.CleanPlate ->
            Evergreen.V7.Awards.CleanPlate

        Evergreen.V6.Awards.MostlyHarmless ->
            Evergreen.V7.Awards.MostlyHarmless

        Evergreen.V6.Awards.SecretWeapon ->
            Evergreen.V7.Awards.SecretWeapon

        Evergreen.V6.Awards.PokerFace ->
            Evergreen.V7.Awards.PokerFace

        Evergreen.V6.Awards.Ghost ->
            Evergreen.V7.Awards.Ghost

        Evergreen.V6.Awards.KnowsTooMuch ->
            Evergreen.V7.Awards.KnowsTooMuch

        Evergreen.V6.Awards.OpenBook ->
            Evergreen.V7.Awards.OpenBook

        Evergreen.V6.Awards.HouseholdName ->
            Evergreen.V7.Awards.HouseholdName

        Evergreen.V6.Awards.QuickDraw ->
            Evergreen.V7.Awards.QuickDraw

        Evergreen.V6.Awards.WideNet ->
            Evergreen.V7.Awards.WideNet

        Evergreen.V6.Awards.Bloodhound ->
            Evergreen.V7.Awards.Bloodhound

        Evergreen.V6.Awards.FashionablyLate ->
            Evergreen.V7.Awards.FashionablyLate

        Evergreen.V6.Awards.HereComesTheJudge ->
            Evergreen.V7.Awards.HereComesTheJudge

        Evergreen.V6.Awards.HereForTheSnacks ->
            Evergreen.V7.Awards.HereForTheSnacks

        Evergreen.V6.Awards.ShowPony ->
            Evergreen.V7.Awards.ShowPony

        Evergreen.V6.Awards.NoDrama ->
            Evergreen.V7.Awards.NoDrama


migrate_Game_Action : Evergreen.V6.Game.Action -> Evergreen.V7.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V6.Game.ChooseMode p0 ->
            Evergreen.V7.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V6.Game.SwitchGame ->
            Evergreen.V7.Game.SwitchGame

        Evergreen.V6.Game.InThings p0 ->
            Evergreen.V7.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V6.Game.Join p0 p1 ->
            Evergreen.V7.Game.Join p0 p1

        Evergreen.V6.Game.Rename p0 p1 ->
            Evergreen.V7.Game.Rename p0 p1

        Evergreen.V6.Game.SetEmblem p0 p1 ->
            Evergreen.V7.Game.SetEmblem p0 p1

        Evergreen.V6.Game.SetWord p0 p1 p2 ->
            Evergreen.V7.Game.SetWord p0 p1 p2

        Evergreen.V6.Game.Finalize p0 ->
            Evergreen.V7.Game.Finalize p0

        Evergreen.V6.Game.Unfinalize p0 ->
            Evergreen.V7.Game.Unfinalize p0

        Evergreen.V6.Game.RemovePlayer p0 ->
            Evergreen.V7.Game.RemovePlayer p0

        Evergreen.V6.Game.MovePlayer p0 p1 ->
            Evergreen.V7.Game.MovePlayer p0 p1

        Evergreen.V6.Game.ShuffleTeams ->
            Evergreen.V7.Game.ShuffleTeams

        Evergreen.V6.Game.SetTeamCount p0 ->
            Evergreen.V7.Game.SetTeamCount p0

        Evergreen.V6.Game.RenameTeam p0 p1 ->
            Evergreen.V7.Game.RenameTeam p0 p1

        Evergreen.V6.Game.LetTeamBehindStart p0 ->
            Evergreen.V7.Game.LetTeamBehindStart p0

        Evergreen.V6.Game.ShowOff p0 ->
            Evergreen.V7.Game.ShowOff p0

        Evergreen.V6.Game.StealHat p0 p1 ->
            Evergreen.V7.Game.StealHat p0 p1

        Evergreen.V6.Game.SetWordsPerPlayer p0 ->
            Evergreen.V7.Game.SetWordsPerPlayer p0

        Evergreen.V6.Game.StartGame ->
            Evergreen.V7.Game.StartGame

        Evergreen.V6.Game.ClaimClues ->
            Evergreen.V7.Game.ClaimClues

        Evergreen.V6.Game.PickClueGiver p0 ->
            Evergreen.V7.Game.PickClueGiver p0

        Evergreen.V6.Game.ReleaseClues ->
            Evergreen.V7.Game.ReleaseClues

        Evergreen.V6.Game.StartClock ->
            Evergreen.V7.Game.StartClock

        Evergreen.V6.Game.Guessed p0 ->
            Evergreen.V7.Game.Guessed p0

        Evergreen.V6.Game.Skip p0 ->
            Evergreen.V7.Game.Skip p0

        Evergreen.V6.Game.UndoGuess ->
            Evergreen.V7.Game.UndoGuess

        Evergreen.V6.Game.Pause ->
            Evergreen.V7.Game.Pause

        Evergreen.V6.Game.Resume ->
            Evergreen.V7.Game.Resume

        Evergreen.V6.Game.AdjustTime p0 ->
            Evergreen.V7.Game.AdjustTime p0

        Evergreen.V6.Game.EndTurn ->
            Evergreen.V7.Game.EndTurn

        Evergreen.V6.Game.ReopenTurn ->
            Evergreen.V7.Game.ReopenTurn

        Evergreen.V6.Game.CountInPlay ->
            Evergreen.V7.Game.CountInPlay

        Evergreen.V6.Game.TakeBack p0 ->
            Evergreen.V7.Game.TakeBack p0

        Evergreen.V6.Game.SetUpTeam p0 ->
            Evergreen.V7.Game.SetUpTeam p0

        Evergreen.V6.Game.AdjustScore p0 p1 ->
            Evergreen.V7.Game.AdjustScore p0 p1

        Evergreen.V6.Game.NextRound ->
            Evergreen.V7.Game.NextRound

        Evergreen.V6.Game.RestartRound ->
            Evergreen.V7.Game.RestartRound

        Evergreen.V6.Game.Undo ->
            Evergreen.V7.Game.Undo

        Evergreen.V6.Game.BackToLobby ->
            Evergreen.V7.Game.BackToLobby

        Evergreen.V6.Game.PlayAgain ->
            Evergreen.V7.Game.PlayAgain

        Evergreen.V6.Game.MakeHost p0 ->
            Evergreen.V7.Game.MakeHost p0

        Evergreen.V6.Game.BecomeHost ->
            Evergreen.V7.Game.BecomeHost


migrate_Game_Clock : Evergreen.V6.Game.Clock -> Evergreen.V7.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V6.Game.Running p0 ->
            Evergreen.V7.Game.Running p0

        Evergreen.V6.Game.Paused p0 ->
            Evergreen.V7.Game.Paused p0


migrate_Game_Game : Evergreen.V6.Game.Game -> Evergreen.V7.Game.Game
migrate_Game_Game old =
    { round = old.round
    , words = old.words
    , bowl = old.bowl
    , solved = old.solved
    , adjustments = old.adjustments
    , upTeam = old.upTeam
    , upNext = Nothing
    , nextTurnMs = old.nextTurnMs
    , turnCount = old.turnCount
    , lastTurn = old.lastTurn |> Maybe.map migrate_Game_LastTurn
    , stage = old.stage |> migrate_Game_Stage
    , wordTimes = old.wordTimes
    , wordSince = old.wordSince
    , turnFrom = old.turnFrom
    , skips = old.skips
    }


migrate_Game_LastTurn : Evergreen.V6.Game.LastTurn -> Evergreen.V7.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V6.Game.Mode -> Evergreen.V7.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V6.Game.Fishbowl ->
            Evergreen.V7.Game.Fishbowl

        Evergreen.V6.Game.Things ->
            Evergreen.V7.Game.Things


migrate_Game_Phase : Evergreen.V6.Game.Phase -> Evergreen.V7.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V6.Game.Lobby ->
            Evergreen.V7.Game.Lobby

        Evergreen.V6.Game.Playing p0 ->
            Evergreen.V7.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V6.Game.PlayingThings p0 ->
            Evergreen.V7.Game.PlayingThings (p0 |> migrate_Things_Game)


migrate_Game_Player : Evergreen.V6.Game.Player -> Evergreen.V7.Game.Player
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


migrate_Game_Room : Evergreen.V6.Game.Room -> Evergreen.V7.Game.Room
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
    , theft = old.theft |> Maybe.map migrate_Game_Theft
    , thefts = old.thefts
    }


migrate_Game_Stage : Evergreen.V6.Game.Stage -> Evergreen.V7.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V6.Game.Between ->
            Evergreen.V7.Game.Between

        Evergreen.V6.Game.Ready p0 ->
            Evergreen.V7.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V6.Game.Guessing p0 ->
            Evergreen.V7.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V6.Game.RoundBreak p0 ->
            Evergreen.V7.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V6.Game.Over ->
            Evergreen.V7.Game.Over


migrate_Game_Theft : Evergreen.V6.Game.Theft -> Evergreen.V7.Game.Theft
migrate_Game_Theft old =
    { thief = old.thief
    , victim = old.victim
    , hat = old.hat |> migrate_Hats_Hat
    }


migrate_Game_Turn : Evergreen.V6.Game.Turn -> Evergreen.V7.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_Hats_Hat : Evergreen.V6.Hats.Hat -> Evergreen.V7.Hats.Hat
migrate_Hats_Hat old =
    case old of
        Evergreen.V6.Hats.Bowler ->
            Evergreen.V7.Hats.Bowler

        Evergreen.V6.Hats.Beret ->
            Evergreen.V7.Hats.Beret

        Evergreen.V6.Hats.Stetson ->
            Evergreen.V7.Hats.Stetson

        Evergreen.V6.Hats.FlatCap ->
            Evergreen.V7.Hats.FlatCap

        Evergreen.V6.Hats.Beanie ->
            Evergreen.V7.Hats.Beanie

        Evergreen.V6.Hats.CaptainsCap ->
            Evergreen.V7.Hats.CaptainsCap

        Evergreen.V6.Hats.SantaHat ->
            Evergreen.V7.Hats.SantaHat


migrate_RoomView_GameView : Evergreen.V6.RoomView.GameView -> Evergreen.V7.RoomView.GameView
migrate_RoomView_GameView old =
    { round = old.round
    , wordsLeft = old.wordsLeft
    , wordsTotal = old.wordsTotal
    , scores = old.scores |> List.map migrate_RoomView_Score
    , upTeam = old.upTeam
    , suggested = old.suggested
    , nextTurnMs = old.nextTurnMs
    , last = old.last |> Maybe.map migrate_RoomView_LastTurnView
    , history = []
    , moment = old.moment |> migrate_RoomView_Moment
    }


migrate_RoomView_LastTurnView : Evergreen.V6.RoomView.LastTurnView -> Evergreen.V7.RoomView.LastTurnView
migrate_RoomView_LastTurnView old =
    { team = old.team
    , player = old.player
    , guessed = old.guessed
    , canFix = old.canFix
    , wordInPlay = old.wordInPlay
    , sameRound = old.sameRound
    , remark = Nothing
    }


migrate_RoomView_Mine : Evergreen.V6.RoomView.Mine -> Evergreen.V7.RoomView.Mine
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
    , mayShowOff = True
    }


migrate_RoomView_Moment : Evergreen.V6.RoomView.Moment -> Evergreen.V7.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V6.RoomView.BetweenTurns ->
            Evergreen.V7.RoomView.BetweenTurns

        Evergreen.V6.RoomView.GettingReady p0 ->
            Evergreen.V7.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V6.RoomView.Guessing p0 ->
            Evergreen.V7.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V6.RoomView.BetweenRounds p0 ->
            Evergreen.V7.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V6.RoomView.GameOver ->
            Evergreen.V7.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V6.RoomView.Person -> Evergreen.V7.RoomView.Person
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


migrate_RoomView_RoomView : Evergreen.V6.RoomView.RoomView -> Evergreen.V7.RoomView.RoomView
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
    , awards = old.awards |> List.map migrate_Awards_Award
    , game = old.game |> Maybe.map migrate_RoomView_GameView
    , things = old.things |> Maybe.map migrate_ThingsView_ThingsView
    }


migrate_RoomView_Score : Evergreen.V6.RoomView.Score -> Evergreen.V7.RoomView.Score
migrate_RoomView_Score old =
    { team = old.team
    , rounds = old.rounds
    , corrections = old.corrections
    , total = old.total
    , gained = old.gained
    , ledBefore = False
    }


migrate_RoomView_TurnView : Evergreen.V6.RoomView.TurnView -> Evergreen.V7.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_ThingsView_Moment : Evergreen.V6.ThingsView.Moment -> Evergreen.V7.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V6.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V7.ThingsView.ChoosingPrompt p0

        Evergreen.V6.ThingsView.WritingAnswers p0 ->
            Evergreen.V7.ThingsView.WritingAnswers p0

        Evergreen.V6.ThingsView.ReadingAnswers p0 ->
            Evergreen.V7.ThingsView.ReadingAnswers p0

        Evergreen.V6.ThingsView.GameOver ->
            Evergreen.V7.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V6.ThingsView.ThingsView -> Evergreen.V7.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V6.Things.Action -> Evergreen.V7.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V6.Things.ClaimJudge ->
            Evergreen.V7.Things.ClaimJudge

        Evergreen.V6.Things.ReleaseJudge ->
            Evergreen.V7.Things.ReleaseJudge

        Evergreen.V6.Things.SetJudge p0 ->
            Evergreen.V7.Things.SetJudge p0

        Evergreen.V6.Things.PickPrompt p0 ->
            Evergreen.V7.Things.PickPrompt p0

        Evergreen.V6.Things.OtherPrompts ->
            Evergreen.V7.Things.OtherPrompts

        Evergreen.V6.Things.ChangePrompt ->
            Evergreen.V7.Things.ChangePrompt

        Evergreen.V6.Things.WriteAnswer p0 p1 ->
            Evergreen.V7.Things.WriteAnswer p0 p1

        Evergreen.V6.Things.EditAnswer p0 ->
            Evergreen.V7.Things.EditAnswer p0

        Evergreen.V6.Things.StartReading ->
            Evergreen.V7.Things.StartReading

        Evergreen.V6.Things.Award p0 p1 ->
            Evergreen.V7.Things.Award p0 p1

        Evergreen.V6.Things.NextPrompt ->
            Evergreen.V7.Things.NextPrompt

        Evergreen.V6.Things.AdjustPoints p0 p1 ->
            Evergreen.V7.Things.AdjustPoints p0 p1

        Evergreen.V6.Things.Finish ->
            Evergreen.V7.Things.Finish


migrate_Things_Game : Evergreen.V6.Things.Game -> Evergreen.V7.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Stage : Evergreen.V6.Things.Stage -> Evergreen.V7.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V6.Things.Choosing p0 ->
            Evergreen.V7.Things.Choosing p0

        Evergreen.V6.Things.Writing p0 ->
            Evergreen.V7.Things.Writing p0

        Evergreen.V6.Things.Reading p0 ->
            Evergreen.V7.Things.Reading p0

        Evergreen.V6.Things.Over ->
            Evergreen.V7.Things.Over


migrate_Things_State : Evergreen.V6.Things.State -> Evergreen.V7.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = old.log
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_FrontendMsg : Evergreen.V6.Types.FrontendMsg -> Evergreen.V7.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V6.Types.UrlClicked p0 ->
            Evergreen.V7.Types.UrlClicked p0

        Evergreen.V6.Types.UrlChanged p0 ->
            Evergreen.V7.Types.UrlChanged p0

        Evergreen.V6.Types.Started p0 ->
            Evergreen.V7.Types.Started p0

        Evergreen.V6.Types.Ticked p0 ->
            Evergreen.V7.Types.Ticked p0

        Evergreen.V6.Types.Received p0 p1 ->
            Evergreen.V7.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V6.Types.PressedCreateRoom ->
            Evergreen.V7.Types.PressedCreateRoom

        Evergreen.V6.Types.TypedCode p0 ->
            Evergreen.V7.Types.TypedCode p0

        Evergreen.V6.Types.PressedOpenCode ->
            Evergreen.V7.Types.PressedOpenCode

        Evergreen.V6.Types.TypedName p0 ->
            Evergreen.V7.Types.TypedName p0

        Evergreen.V6.Types.PickedCreature p0 ->
            Evergreen.V7.Types.PickedCreature p0

        Evergreen.V6.Types.ShowedOff p0 ->
            Evergreen.V7.Types.ShowedOff p0

        Evergreen.V6.Types.PressedJoin ->
            Evergreen.V7.Types.PressedJoin

        Evergreen.V6.Types.PressedWatch ->
            Evergreen.V7.Types.PressedWatch

        Evergreen.V6.Types.PressedAddPerson ->
            Evergreen.V7.Types.PressedAddPerson

        Evergreen.V6.Types.PressedCancelAdd ->
            Evergreen.V7.Types.PressedCancelAdd

        Evergreen.V6.Types.TypedWord p0 p1 p2 ->
            Evergreen.V7.Types.TypedWord p0 p1 p2

        Evergreen.V6.Types.TypedPrompt p0 ->
            Evergreen.V7.Types.TypedPrompt p0

        Evergreen.V6.Types.TypedAnswer p0 p1 ->
            Evergreen.V7.Types.TypedAnswer p0 p1

        Evergreen.V6.Types.PressedAnswer p0 ->
            Evergreen.V7.Types.PressedAnswer p0

        Evergreen.V6.Types.PressedAnswerCard p0 ->
            Evergreen.V7.Types.PressedAnswerCard p0

        Evergreen.V6.Types.PressedShare p0 ->
            Evergreen.V7.Types.PressedShare p0

        Evergreen.V6.Types.PressedMute ->
            Evergreen.V7.Types.PressedMute

        Evergreen.V6.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V7.Types.PressedRenameTeam p0 p1

        Evergreen.V6.Types.TypedTeamName p0 ->
            Evergreen.V7.Types.TypedTeamName p0

        Evergreen.V6.Types.PressedSaveTeamName ->
            Evergreen.V7.Types.PressedSaveTeamName

        Evergreen.V6.Types.PressedHost ->
            Evergreen.V7.Types.PressedHost

        Evergreen.V6.Types.PickedHostTab p0 ->
            Evergreen.V7.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V6.Types.PressedPerson p0 ->
            Evergreen.V7.Types.PressedPerson p0

        Evergreen.V6.Types.Asked p0 ->
            Evergreen.V7.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V6.Types.Did p0 ->
            Evergreen.V7.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V6.Types.ChangedMind ->
            Evergreen.V7.Types.ChangedMind

        Evergreen.V6.Types.PressedSkipTitles ->
            Evergreen.V7.Types.PressedSkipTitles


migrate_Types_HostTab : Evergreen.V6.Types.HostTab -> Evergreen.V7.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V6.Types.NowTab ->
            Evergreen.V7.Types.NowTab

        Evergreen.V6.Types.PeopleTab ->
            Evergreen.V7.Types.PeopleTab

        Evergreen.V6.Types.GameTab ->
            Evergreen.V7.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V6.Types.RoomStatus -> Evergreen.V7.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V6.Types.NoRoom ->
            Evergreen.V7.Types.NoRoom

        Evergreen.V6.Types.Opening p0 ->
            Evergreen.V7.Types.Opening p0

        Evergreen.V6.Types.Missing p0 ->
            Evergreen.V7.Types.Missing p0

        Evergreen.V6.Types.InRoom p0 ->
            Evergreen.V7.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V6.Types.MeetingRegulars p0 ->
            Evergreen.V7.Types.MeetingRegulars p0


migrate_Types_ToFrontend : Evergreen.V6.Types.ToFrontend -> Evergreen.V7.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V6.Types.Hello ->
            Evergreen.V7.Types.Hello

        Evergreen.V6.Types.RoomIs p0 ->
            Evergreen.V7.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V6.Types.NoSuchRoom p0 ->
            Evergreen.V7.Types.NoSuchRoom p0
