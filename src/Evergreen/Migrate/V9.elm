module Evergreen.Migrate.V9 exposing (..)

{-| Rooms carry on where they were, and every team keeps the color and the name it
had. Who picks the color and the name is worked out from who has finished, so it
needs nothing here. A phone's own screen gets the rest with the next room update.
-}

import Dict
import Evergreen.V8.Awards
import Evergreen.V8.Game
import Evergreen.V8.Hats
import Evergreen.V8.Rides
import Evergreen.V8.RoomView
import Evergreen.V8.Things
import Evergreen.V8.ThingsView
import Evergreen.V8.Types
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


frontendModel : Evergreen.V8.Types.FrontendModel -> ModelMigration Evergreen.V9.Types.FrontendModel Evergreen.V9.Types.FrontendMsg
frontendModel old =
    ModelMigrated ( migrate_Types_FrontendModel old, Cmd.none )


backendModel : Evergreen.V8.Types.BackendModel -> ModelMigration Evergreen.V9.Types.BackendModel Evergreen.V9.Types.BackendMsg
backendModel old =
    ModelMigrated ( migrate_Types_BackendModel old, Cmd.none )


frontendMsg : Evergreen.V8.Types.FrontendMsg -> MsgMigration Evergreen.V9.Types.FrontendMsg Evergreen.V9.Types.FrontendMsg
frontendMsg old =
    MsgMigrated ( migrate_Types_FrontendMsg old, Cmd.none )


toBackend : Evergreen.V8.Types.ToBackend -> MsgMigration Evergreen.V9.Types.ToBackend Evergreen.V9.Types.BackendMsg
toBackend old =
    MsgMigrated ( migrate_Types_ToBackend old, Cmd.none )


backendMsg : Evergreen.V8.Types.BackendMsg -> MsgMigration Evergreen.V9.Types.BackendMsg Evergreen.V9.Types.BackendMsg
backendMsg old =
    MsgMigrated ( migrate_Types_BackendMsg old, Cmd.none )


toFrontend : Evergreen.V8.Types.ToFrontend -> MsgMigration Evergreen.V9.Types.ToFrontend Evergreen.V9.Types.FrontendMsg
toFrontend old =
    MsgMigrated ( migrate_Types_ToFrontend old, Cmd.none )


migrate_Types_BackendModel : Evergreen.V8.Types.BackendModel -> Evergreen.V9.Types.BackendModel
migrate_Types_BackendModel old =
    { rooms = old.rooms |> Dict.map (\_ -> migrate_Game_Room)
    , phones = old.phones
    , roomsMade = old.roomsMade
    }


migrate_Types_FrontendModel : Evergreen.V8.Types.FrontendModel -> Evergreen.V9.Types.FrontendModel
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
    , renaming = old.renaming
    }


migrate_Awards_Award : Evergreen.V8.Awards.Award -> Evergreen.V9.Awards.Award
migrate_Awards_Award old =
    { player = old.player
    , title = old.title |> migrate_Awards_Title
    , count = old.count
    , other = old.other
    , word = old.word
    }


migrate_Awards_Title : Evergreen.V8.Awards.Title -> Evergreen.V9.Awards.Title
migrate_Awards_Title old =
    case old of
        Evergreen.V8.Awards.EvilGenius ->
            Evergreen.V9.Awards.EvilGenius

        Evergreen.V8.Awards.SlowBurn ->
            Evergreen.V9.Awards.SlowBurn

        Evergreen.V8.Awards.BuzzerBeater ->
            Evergreen.V9.Awards.BuzzerBeater

        Evergreen.V8.Awards.PickyEater ->
            Evergreen.V9.Awards.PickyEater

        Evergreen.V8.Awards.OnARoll ->
            Evergreen.V9.Awards.OnARoll

        Evergreen.V8.Awards.TheCloser ->
            Evergreen.V9.Awards.TheCloser

        Evergreen.V8.Awards.QuickCatch ->
            Evergreen.V9.Awards.QuickCatch

        Evergreen.V8.Awards.FastestFins ->
            Evergreen.V9.Awards.FastestFins

        Evergreen.V8.Awards.MindReader ->
            Evergreen.V9.Awards.MindReader

        Evergreen.V8.Awards.SoftTouch ->
            Evergreen.V9.Awards.SoftTouch

        Evergreen.V8.Awards.LikeClockwork ->
            Evergreen.V9.Awards.LikeClockwork

        Evergreen.V8.Awards.CleanPlate ->
            Evergreen.V9.Awards.CleanPlate

        Evergreen.V8.Awards.MostlyHarmless ->
            Evergreen.V9.Awards.MostlyHarmless

        Evergreen.V8.Awards.SecretWeapon ->
            Evergreen.V9.Awards.SecretWeapon

        Evergreen.V8.Awards.PokerFace ->
            Evergreen.V9.Awards.PokerFace

        Evergreen.V8.Awards.Ghost ->
            Evergreen.V9.Awards.Ghost

        Evergreen.V8.Awards.KnowsTooMuch ->
            Evergreen.V9.Awards.KnowsTooMuch

        Evergreen.V8.Awards.OpenBook ->
            Evergreen.V9.Awards.OpenBook

        Evergreen.V8.Awards.HouseholdName ->
            Evergreen.V9.Awards.HouseholdName

        Evergreen.V8.Awards.QuickDraw ->
            Evergreen.V9.Awards.QuickDraw

        Evergreen.V8.Awards.WideNet ->
            Evergreen.V9.Awards.WideNet

        Evergreen.V8.Awards.Bloodhound ->
            Evergreen.V9.Awards.Bloodhound

        Evergreen.V8.Awards.FashionablyLate ->
            Evergreen.V9.Awards.FashionablyLate

        Evergreen.V8.Awards.HereComesTheJudge ->
            Evergreen.V9.Awards.HereComesTheJudge

        Evergreen.V8.Awards.HereForTheSnacks ->
            Evergreen.V9.Awards.HereForTheSnacks

        Evergreen.V8.Awards.ShowPony ->
            Evergreen.V9.Awards.ShowPony

        Evergreen.V8.Awards.NoDrama ->
            Evergreen.V9.Awards.NoDrama


migrate_Game_Action : Evergreen.V8.Game.Action -> Evergreen.V9.Game.Action
migrate_Game_Action old =
    case old of
        Evergreen.V8.Game.ChooseMode p0 ->
            Evergreen.V9.Game.ChooseMode (p0 |> migrate_Game_Mode)

        Evergreen.V8.Game.SwitchGame ->
            Evergreen.V9.Game.SwitchGame

        Evergreen.V8.Game.InThings p0 ->
            Evergreen.V9.Game.InThings (p0 |> migrate_Things_Action)

        Evergreen.V8.Game.Join p0 p1 ->
            Evergreen.V9.Game.Join p0 p1

        Evergreen.V8.Game.Rename p0 p1 ->
            Evergreen.V9.Game.Rename p0 p1

        Evergreen.V8.Game.SetEmblem p0 p1 ->
            Evergreen.V9.Game.SetEmblem p0 p1

        Evergreen.V8.Game.SetWord p0 p1 p2 ->
            Evergreen.V9.Game.SetWord p0 p1 p2

        Evergreen.V8.Game.Finalize p0 ->
            Evergreen.V9.Game.Finalize p0

        Evergreen.V8.Game.Unfinalize p0 ->
            Evergreen.V9.Game.Unfinalize p0

        Evergreen.V8.Game.RemovePlayer p0 ->
            Evergreen.V9.Game.RemovePlayer p0

        Evergreen.V8.Game.MovePlayer p0 p1 ->
            Evergreen.V9.Game.MovePlayer p0 p1

        Evergreen.V8.Game.ShuffleTeams ->
            Evergreen.V9.Game.ShuffleTeams

        Evergreen.V8.Game.SetTeamCount p0 ->
            Evergreen.V9.Game.SetTeamCount p0

        Evergreen.V8.Game.RenameTeam p0 p1 ->
            Evergreen.V9.Game.RenameTeam p0 p1

        Evergreen.V8.Game.LetTeamBehindStart p0 ->
            Evergreen.V9.Game.LetTeamBehindStart p0

        Evergreen.V8.Game.ShowOff p0 ->
            Evergreen.V9.Game.ShowOff p0

        Evergreen.V8.Game.StealHat p0 p1 ->
            Evergreen.V9.Game.StealHat p0 p1

        Evergreen.V8.Game.PickRide p0 p1 ->
            Evergreen.V9.Game.PickRide p0 (p1 |> migrate_Rides_Ride)

        Evergreen.V8.Game.SetWordsPerPlayer p0 ->
            Evergreen.V9.Game.SetWordsPerPlayer p0

        Evergreen.V8.Game.StartGame ->
            Evergreen.V9.Game.StartGame

        Evergreen.V8.Game.ClaimClues ->
            Evergreen.V9.Game.ClaimClues

        Evergreen.V8.Game.PickClueGiver p0 ->
            Evergreen.V9.Game.PickClueGiver p0

        Evergreen.V8.Game.ReleaseClues ->
            Evergreen.V9.Game.ReleaseClues

        Evergreen.V8.Game.StartClock ->
            Evergreen.V9.Game.StartClock

        Evergreen.V8.Game.Guessed p0 ->
            Evergreen.V9.Game.Guessed p0

        Evergreen.V8.Game.Skip p0 ->
            Evergreen.V9.Game.Skip p0

        Evergreen.V8.Game.UndoGuess ->
            Evergreen.V9.Game.UndoGuess

        Evergreen.V8.Game.Pause ->
            Evergreen.V9.Game.Pause

        Evergreen.V8.Game.Resume ->
            Evergreen.V9.Game.Resume

        Evergreen.V8.Game.AdjustTime p0 ->
            Evergreen.V9.Game.AdjustTime p0

        Evergreen.V8.Game.EndTurn ->
            Evergreen.V9.Game.EndTurn

        Evergreen.V8.Game.ReopenTurn ->
            Evergreen.V9.Game.ReopenTurn

        Evergreen.V8.Game.CountInPlay ->
            Evergreen.V9.Game.CountInPlay

        Evergreen.V8.Game.TakeBack p0 ->
            Evergreen.V9.Game.TakeBack p0

        Evergreen.V8.Game.SetUpTeam p0 ->
            Evergreen.V9.Game.SetUpTeam p0

        Evergreen.V8.Game.AdjustScore p0 p1 ->
            Evergreen.V9.Game.AdjustScore p0 p1

        Evergreen.V8.Game.NextRound ->
            Evergreen.V9.Game.NextRound

        Evergreen.V8.Game.RestartRound ->
            Evergreen.V9.Game.RestartRound

        Evergreen.V8.Game.Undo ->
            Evergreen.V9.Game.Undo

        Evergreen.V8.Game.BackToLobby ->
            Evergreen.V9.Game.BackToLobby

        Evergreen.V8.Game.PlayAgain ->
            Evergreen.V9.Game.PlayAgain

        Evergreen.V8.Game.MakeHost p0 ->
            Evergreen.V9.Game.MakeHost p0

        Evergreen.V8.Game.BecomeHost ->
            Evergreen.V9.Game.BecomeHost


migrate_Game_Clock : Evergreen.V8.Game.Clock -> Evergreen.V9.Game.Clock
migrate_Game_Clock old =
    case old of
        Evergreen.V8.Game.Running p0 ->
            Evergreen.V9.Game.Running p0

        Evergreen.V8.Game.Paused p0 ->
            Evergreen.V9.Game.Paused p0


migrate_Game_Game : Evergreen.V8.Game.Game -> Evergreen.V9.Game.Game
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


migrate_Game_LastTurn : Evergreen.V8.Game.LastTurn -> Evergreen.V9.Game.LastTurn
migrate_Game_LastTurn old =
    { turn = old.turn |> migrate_Game_Turn
    , inPlay = old.inPlay
    , round = old.round
    }


migrate_Game_Mode : Evergreen.V8.Game.Mode -> Evergreen.V9.Game.Mode
migrate_Game_Mode old =
    case old of
        Evergreen.V8.Game.Fishbowl ->
            Evergreen.V9.Game.Fishbowl

        Evergreen.V8.Game.Things ->
            Evergreen.V9.Game.Things


migrate_Game_Phase : Evergreen.V8.Game.Phase -> Evergreen.V9.Game.Phase
migrate_Game_Phase old =
    case old of
        Evergreen.V8.Game.Lobby ->
            Evergreen.V9.Game.Lobby

        Evergreen.V8.Game.Playing p0 ->
            Evergreen.V9.Game.Playing (p0 |> migrate_Game_Game)

        Evergreen.V8.Game.PlayingThings p0 ->
            Evergreen.V9.Game.PlayingThings (p0 |> migrate_Things_Game)


migrate_Game_Player : Evergreen.V8.Game.Player -> Evergreen.V9.Game.Player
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


migrate_Game_Room : Evergreen.V8.Game.Room -> Evergreen.V9.Game.Room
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
    , rides = old.rides |> Dict.map (\_ -> migrate_Rides_Ride)
    , colors = List.indexedMap (\team _ -> colorOf team) old.teamNames
    }


{-| Until now a team's color went by its place.
-}
colorOf : Int -> Evergreen.V9.TeamColor.TeamColor
colorOf team =
    case team of
        0 ->
            Evergreen.V9.TeamColor.Coral

        1 ->
            Evergreen.V9.TeamColor.Lagoon

        2 ->
            Evergreen.V9.TeamColor.Kelp

        _ ->
            Evergreen.V9.TeamColor.Moonlight


migrate_Game_Stage : Evergreen.V8.Game.Stage -> Evergreen.V9.Game.Stage
migrate_Game_Stage old =
    case old of
        Evergreen.V8.Game.Between ->
            Evergreen.V9.Game.Between

        Evergreen.V8.Game.Ready p0 ->
            Evergreen.V9.Game.Ready (p0 |> migrate_Game_Turn)

        Evergreen.V8.Game.Guessing p0 ->
            Evergreen.V9.Game.Guessing (p0 |> migrate_Game_Turn)

        Evergreen.V8.Game.RoundBreak p0 ->
            Evergreen.V9.Game.RoundBreak (p0 |> migrate_Game_Turn)

        Evergreen.V8.Game.Over ->
            Evergreen.V9.Game.Over


migrate_Game_Theft : Evergreen.V8.Game.Theft -> Evergreen.V9.Game.Theft
migrate_Game_Theft old =
    { thief = old.thief
    , victim = old.victim
    , hat = old.hat |> migrate_Hats_Hat
    }


migrate_Game_Turn : Evergreen.V8.Game.Turn -> Evergreen.V9.Game.Turn
migrate_Game_Turn old =
    { id = old.id
    , session = old.session
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    }


migrate_Hats_Hat : Evergreen.V8.Hats.Hat -> Evergreen.V9.Hats.Hat
migrate_Hats_Hat old =
    case old of
        Evergreen.V8.Hats.Bowler ->
            Evergreen.V9.Hats.Bowler

        Evergreen.V8.Hats.Beret ->
            Evergreen.V9.Hats.Beret

        Evergreen.V8.Hats.Stetson ->
            Evergreen.V9.Hats.Stetson

        Evergreen.V8.Hats.FlatCap ->
            Evergreen.V9.Hats.FlatCap

        Evergreen.V8.Hats.Beanie ->
            Evergreen.V9.Hats.Beanie

        Evergreen.V8.Hats.CaptainsCap ->
            Evergreen.V9.Hats.CaptainsCap

        Evergreen.V8.Hats.SantaHat ->
            Evergreen.V9.Hats.SantaHat


migrate_Rides_Ride : Evergreen.V8.Rides.Ride -> Evergreen.V9.Rides.Ride
migrate_Rides_Ride old =
    case old of
        Evergreen.V8.Rides.PirateShip ->
            Evergreen.V9.Rides.PirateShip

        Evergreen.V8.Rides.Submarine ->
            Evergreen.V9.Rides.Submarine

        Evergreen.V8.Rides.Canoe ->
            Evergreen.V9.Rides.Canoe

        Evergreen.V8.Rides.Bathtub ->
            Evergreen.V9.Rides.Bathtub

        Evergreen.V8.Rides.Couch ->
            Evergreen.V9.Rides.Couch


migrate_RoomView_Boat : Evergreen.V8.RoomView.Boat -> Evergreen.V9.RoomView.Boat
migrate_RoomView_Boat old =
    { team = old.team
    , color = colorOf old.team
    , ride = old.ride |> Maybe.map migrate_Rides_Ride
    , captain = old.captain
    , painter = Nothing
    , namer = Nothing
    , upForGrabs = []
    }


migrate_RoomView_GameView : Evergreen.V8.RoomView.GameView -> Evergreen.V9.RoomView.GameView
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


migrate_RoomView_LastTurnView : Evergreen.V8.RoomView.LastTurnView -> Evergreen.V9.RoomView.LastTurnView
migrate_RoomView_LastTurnView old =
    { team = old.team
    , player = old.player
    , guessed = old.guessed
    , canFix = old.canFix
    , wordInPlay = old.wordInPlay
    , sameRound = old.sameRound
    , remark = old.remark |> Maybe.map migrate_Awards_Award
    }


migrate_RoomView_Mine : Evergreen.V8.RoomView.Mine -> Evergreen.V9.RoomView.Mine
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


migrate_RoomView_Moment : Evergreen.V8.RoomView.Moment -> Evergreen.V9.RoomView.Moment
migrate_RoomView_Moment old =
    case old of
        Evergreen.V8.RoomView.BetweenTurns ->
            Evergreen.V9.RoomView.BetweenTurns

        Evergreen.V8.RoomView.GettingReady p0 ->
            Evergreen.V9.RoomView.GettingReady (p0 |> migrate_RoomView_TurnView)

        Evergreen.V8.RoomView.Guessing p0 ->
            Evergreen.V9.RoomView.Guessing (p0 |> migrate_RoomView_TurnView)

        Evergreen.V8.RoomView.BetweenRounds p0 ->
            Evergreen.V9.RoomView.BetweenRounds (p0 |> migrate_RoomView_TurnView)

        Evergreen.V8.RoomView.GameOver ->
            Evergreen.V9.RoomView.GameOver


migrate_RoomView_Person : Evergreen.V8.RoomView.Person -> Evergreen.V9.RoomView.Person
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


migrate_RoomView_RoomView : Evergreen.V8.RoomView.RoomView -> Evergreen.V9.RoomView.RoomView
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
    }


migrate_RoomView_TurnView : Evergreen.V8.RoomView.TurnView -> Evergreen.V9.RoomView.TurnView
migrate_RoomView_TurnView old =
    { mine = old.mine
    , player = old.player
    , team = old.team
    , clock = old.clock |> migrate_Game_Clock
    , word = old.word
    , canUndoGuess = old.canUndoGuess
    }


migrate_ThingsView_Moment : Evergreen.V8.ThingsView.Moment -> Evergreen.V9.ThingsView.Moment
migrate_ThingsView_Moment old =
    case old of
        Evergreen.V8.ThingsView.ChoosingPrompt p0 ->
            Evergreen.V9.ThingsView.ChoosingPrompt p0

        Evergreen.V8.ThingsView.WritingAnswers p0 ->
            Evergreen.V9.ThingsView.WritingAnswers p0

        Evergreen.V8.ThingsView.ReadingAnswers p0 ->
            Evergreen.V9.ThingsView.ReadingAnswers p0

        Evergreen.V8.ThingsView.GameOver ->
            Evergreen.V9.ThingsView.GameOver


migrate_ThingsView_ThingsView : Evergreen.V8.ThingsView.ThingsView -> Evergreen.V9.ThingsView.ThingsView
migrate_ThingsView_ThingsView old =
    { round = old.round
    , judge = old.judge
    , judgeClaimed = old.judgeClaimed
    , judgeHere = old.judgeHere
    , points = old.points
    , canUndo = old.canUndo
    , moment = old.moment |> migrate_ThingsView_Moment
    }


migrate_Things_Action : Evergreen.V8.Things.Action -> Evergreen.V9.Things.Action
migrate_Things_Action old =
    case old of
        Evergreen.V8.Things.ClaimJudge ->
            Evergreen.V9.Things.ClaimJudge

        Evergreen.V8.Things.ReleaseJudge ->
            Evergreen.V9.Things.ReleaseJudge

        Evergreen.V8.Things.SetJudge p0 ->
            Evergreen.V9.Things.SetJudge p0

        Evergreen.V8.Things.PickPrompt p0 ->
            Evergreen.V9.Things.PickPrompt p0

        Evergreen.V8.Things.OtherPrompts ->
            Evergreen.V9.Things.OtherPrompts

        Evergreen.V8.Things.ChangePrompt ->
            Evergreen.V9.Things.ChangePrompt

        Evergreen.V8.Things.WriteAnswer p0 p1 ->
            Evergreen.V9.Things.WriteAnswer p0 p1

        Evergreen.V8.Things.EditAnswer p0 ->
            Evergreen.V9.Things.EditAnswer p0

        Evergreen.V8.Things.StartReading ->
            Evergreen.V9.Things.StartReading

        Evergreen.V8.Things.Award p0 p1 ->
            Evergreen.V9.Things.Award p0 p1

        Evergreen.V8.Things.NextPrompt ->
            Evergreen.V9.Things.NextPrompt

        Evergreen.V8.Things.AdjustPoints p0 p1 ->
            Evergreen.V9.Things.AdjustPoints p0 p1

        Evergreen.V8.Things.Finish ->
            Evergreen.V9.Things.Finish


migrate_Things_Game : Evergreen.V8.Things.Game -> Evergreen.V9.Things.Game
migrate_Things_Game old =
    { state = old.state |> migrate_Things_State
    , history = old.history |> List.map migrate_Things_State
    , seen = old.seen
    , seed = old.seed
    }


migrate_Things_Stage : Evergreen.V8.Things.Stage -> Evergreen.V9.Things.Stage
migrate_Things_Stage old =
    case old of
        Evergreen.V8.Things.Choosing p0 ->
            Evergreen.V9.Things.Choosing p0

        Evergreen.V8.Things.Writing p0 ->
            Evergreen.V9.Things.Writing p0

        Evergreen.V8.Things.Reading p0 ->
            Evergreen.V9.Things.Reading p0

        Evergreen.V8.Things.Over ->
            Evergreen.V9.Things.Over


migrate_Things_State : Evergreen.V8.Things.State -> Evergreen.V9.Things.State
migrate_Things_State old =
    { round = old.round
    , judge = old.judge
    , judgeSession = old.judgeSession
    , judged = old.judged
    , points = old.points
    , log = old.log
    , stage = old.stage |> migrate_Things_Stage
    }


migrate_Types_BackendMsg : Evergreen.V8.Types.BackendMsg -> Evergreen.V9.Types.BackendMsg
migrate_Types_BackendMsg old =
    case old of
        Evergreen.V8.Types.Connected p0 p1 ->
            Evergreen.V9.Types.Connected p0 p1

        Evergreen.V8.Types.Disconnected p0 p1 ->
            Evergreen.V9.Types.Disconnected p0 p1

        Evergreen.V8.Types.GotRequest p0 p1 p2 p3 ->
            Evergreen.V9.Types.GotRequest p0 p1 (p2 |> migrate_Types_ToBackend) p3

        Evergreen.V8.Types.CheckedClocks p0 ->
            Evergreen.V9.Types.CheckedClocks p0


migrate_Types_FrontendMsg : Evergreen.V8.Types.FrontendMsg -> Evergreen.V9.Types.FrontendMsg
migrate_Types_FrontendMsg old =
    case old of
        Evergreen.V8.Types.UrlClicked p0 ->
            Evergreen.V9.Types.UrlClicked p0

        Evergreen.V8.Types.UrlChanged p0 ->
            Evergreen.V9.Types.UrlChanged p0

        Evergreen.V8.Types.Started p0 ->
            Evergreen.V9.Types.Started p0

        Evergreen.V8.Types.Ticked p0 ->
            Evergreen.V9.Types.Ticked p0

        Evergreen.V8.Types.Received p0 p1 ->
            Evergreen.V9.Types.Received (p0 |> migrate_RoomView_RoomView) p1

        Evergreen.V8.Types.PressedCreateRoom ->
            Evergreen.V9.Types.PressedCreateRoom

        Evergreen.V8.Types.TypedCode p0 ->
            Evergreen.V9.Types.TypedCode p0

        Evergreen.V8.Types.PressedOpenCode ->
            Evergreen.V9.Types.PressedOpenCode

        Evergreen.V8.Types.TypedName p0 ->
            Evergreen.V9.Types.TypedName p0

        Evergreen.V8.Types.PickedCreature p0 ->
            Evergreen.V9.Types.PickedCreature p0

        Evergreen.V8.Types.ShowedOff p0 ->
            Evergreen.V9.Types.ShowedOff p0

        Evergreen.V8.Types.PressedJoin ->
            Evergreen.V9.Types.PressedJoin

        Evergreen.V8.Types.PressedWatch ->
            Evergreen.V9.Types.PressedWatch

        Evergreen.V8.Types.PressedAddPerson ->
            Evergreen.V9.Types.PressedAddPerson

        Evergreen.V8.Types.PressedCancelAdd ->
            Evergreen.V9.Types.PressedCancelAdd

        Evergreen.V8.Types.TypedWord p0 p1 p2 ->
            Evergreen.V9.Types.TypedWord p0 p1 p2

        Evergreen.V8.Types.TypedPrompt p0 ->
            Evergreen.V9.Types.TypedPrompt p0

        Evergreen.V8.Types.TypedAnswer p0 p1 ->
            Evergreen.V9.Types.TypedAnswer p0 p1

        Evergreen.V8.Types.PressedAnswer p0 ->
            Evergreen.V9.Types.PressedAnswer p0

        Evergreen.V8.Types.PressedAnswerCard p0 ->
            Evergreen.V9.Types.PressedAnswerCard p0

        Evergreen.V8.Types.PressedShare p0 ->
            Evergreen.V9.Types.PressedShare p0

        Evergreen.V8.Types.PressedMute ->
            Evergreen.V9.Types.PressedMute

        Evergreen.V8.Types.PressedRenameTeam p0 p1 ->
            Evergreen.V9.Types.PressedRenameTeam p0 p1

        Evergreen.V8.Types.TypedTeamName p0 ->
            Evergreen.V9.Types.TypedTeamName p0

        Evergreen.V8.Types.PressedSaveTeamName ->
            Evergreen.V9.Types.PressedSaveTeamName

        Evergreen.V8.Types.PressedHost ->
            Evergreen.V9.Types.PressedHost

        Evergreen.V8.Types.PickedHostTab p0 ->
            Evergreen.V9.Types.PickedHostTab (p0 |> migrate_Types_HostTab)

        Evergreen.V8.Types.PressedPerson p0 ->
            Evergreen.V9.Types.PressedPerson p0

        Evergreen.V8.Types.Asked p0 ->
            Evergreen.V9.Types.Asked (p0 |> migrate_Game_Action)

        Evergreen.V8.Types.Did p0 ->
            Evergreen.V9.Types.Did (p0 |> migrate_Game_Action)

        Evergreen.V8.Types.ChangedMind ->
            Evergreen.V9.Types.ChangedMind

        Evergreen.V8.Types.PressedSkipTitles ->
            Evergreen.V9.Types.PressedSkipTitles


migrate_Types_HostTab : Evergreen.V8.Types.HostTab -> Evergreen.V9.Types.HostTab
migrate_Types_HostTab old =
    case old of
        Evergreen.V8.Types.NowTab ->
            Evergreen.V9.Types.NowTab

        Evergreen.V8.Types.PeopleTab ->
            Evergreen.V9.Types.PeopleTab

        Evergreen.V8.Types.GameTab ->
            Evergreen.V9.Types.GameTab


migrate_Types_RoomStatus : Evergreen.V8.Types.RoomStatus -> Evergreen.V9.Types.RoomStatus
migrate_Types_RoomStatus old =
    case old of
        Evergreen.V8.Types.NoRoom ->
            Evergreen.V9.Types.NoRoom

        Evergreen.V8.Types.Opening p0 ->
            Evergreen.V9.Types.Opening p0

        Evergreen.V8.Types.Missing p0 ->
            Evergreen.V9.Types.Missing p0

        Evergreen.V8.Types.InRoom p0 ->
            Evergreen.V9.Types.InRoom (p0 |> migrate_RoomView_RoomView)

        Evergreen.V8.Types.MeetingRegulars p0 ->
            Evergreen.V9.Types.MeetingRegulars p0


migrate_Types_ToBackend : Evergreen.V8.Types.ToBackend -> Evergreen.V9.Types.ToBackend
migrate_Types_ToBackend old =
    case old of
        Evergreen.V8.Types.CreateRoom ->
            Evergreen.V9.Types.CreateRoom

        Evergreen.V8.Types.OpenRoom p0 ->
            Evergreen.V9.Types.OpenRoom p0

        Evergreen.V8.Types.Do p0 p1 ->
            Evergreen.V9.Types.Do p0 (p1 |> migrate_Game_Action)


migrate_Types_ToFrontend : Evergreen.V8.Types.ToFrontend -> Evergreen.V9.Types.ToFrontend
migrate_Types_ToFrontend old =
    case old of
        Evergreen.V8.Types.Hello ->
            Evergreen.V9.Types.Hello

        Evergreen.V8.Types.RoomIs p0 ->
            Evergreen.V9.Types.RoomIs (p0 |> migrate_RoomView_RoomView)

        Evergreen.V8.Types.NoSuchRoom p0 ->
            Evergreen.V9.Types.NoSuchRoom p0
