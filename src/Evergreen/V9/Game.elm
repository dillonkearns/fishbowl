module Evergreen.V9.Game exposing (..)

import Dict
import Evergreen.V9.Awards
import Evergreen.V9.Hats
import Evergreen.V9.Rides
import Evergreen.V9.TeamColor
import Evergreen.V9.Things
import Random
import Set


type Mode
    = Fishbowl
    | Things


type alias PlayerId =
    Int


type alias TeamId =
    Int


type alias Theft =
    { thief : PlayerId
    , victim : PlayerId
    , hat : Evergreen.V9.Hats.Hat
    }


type Job
    = PicksRide
    | PicksColor
    | PicksName


type alias WordId =
    Int


type Clock
    = Running Int
    | Paused Int


type Action
    = ChooseMode Mode
    | SwitchGame
    | InThings Evergreen.V9.Things.Action
    | Join String Int
    | Rename PlayerId String
    | SetEmblem PlayerId Int
    | SetWord PlayerId Int String
    | Finalize PlayerId
    | Unfinalize PlayerId
    | RemovePlayer PlayerId
    | MovePlayer PlayerId TeamId
    | ShuffleTeams
    | SetTeamCount Int
    | RenameTeam TeamId String
    | LetTeamBehindStart Bool
    | ShowOff PlayerId
    | StealHat PlayerId PlayerId
    | PickRide TeamId Evergreen.V9.Rides.Ride
    | PickColor TeamId Evergreen.V9.TeamColor.TeamColor
    | SetWordsPerPlayer Int
    | StartGame
    | ClaimClues
    | PickClueGiver PlayerId
    | ReleaseClues
    | StartClock
    | Guessed WordId
    | Skip WordId
    | UndoGuess
    | Pause
    | Resume
    | AdjustTime Int
    | EndTurn
    | ReopenTurn
    | CountInPlay
    | TakeBack WordId
    | SetUpTeam TeamId
    | AdjustScore TeamId Int
    | NextRound
    | RestartRound
    | Undo
    | BackToLobby
    | PlayAgain
    | MakeHost PlayerId
    | BecomeHost


type alias Session =
    String


type alias Player =
    { name : String
    , emblem : Int
    , team : TeamId
    , session : Session
    , words : List String
    , finalized : Bool
    , finishedAt : Maybe Int
    , cluesGiven : Int
    , wins : Int
    , shows : Int
    , showedAt : Int
    , title : Maybe Evergreen.V9.Awards.Title
    , hat : Maybe Evergreen.V9.Hats.Hat
    , hatAt : Int
    , hatMoves : Int
    , stoleAt : Int
    , robbed :
        Maybe
            { by : PlayerId
            , hat : Evergreen.V9.Hats.Hat
            }
    }


type alias Word =
    { text : String
    , by : PlayerId
    }


type alias Solved =
    { word : WordId
    , team : TeamId
    , round : Int
    , turn : Int
    , by : Maybe PlayerId
    , ms : Maybe Int
    , into : Maybe Int
    , left : Maybe Int
    }


type alias Turn =
    { id : Int
    , session : Session
    , player : Maybe PlayerId
    , team : TeamId
    , clock : Clock
    }


type alias LastTurn =
    { turn : Turn
    , inPlay : Maybe WordId
    , round : Int
    }


type Stage
    = Between
    | Ready Turn
    | Guessing Turn
    | RoundBreak Turn
    | Over


type alias Game =
    { round : Int
    , words : Dict.Dict WordId Word
    , bowl : List WordId
    , solved : List Solved
    , adjustments : Dict.Dict TeamId Int
    , upTeam : TeamId
    , upNext : Maybe PlayerId
    , nextTurnMs : Int
    , turnCount : Int
    , lastTurn : Maybe LastTurn
    , stage : Stage
    , wordTimes : Dict.Dict WordId Int
    , wordSince : Int
    , turnFrom : Int
    , skips : Dict.Dict PlayerId Int
    }


type Phase
    = Lobby
    | Playing Game
    | PlayingThings Evergreen.V9.Things.Game


type alias Room =
    { code : String
    , createdAt : Int
    , mode : Mode
    , hosts : Set.Set Session
    , wordsPerPlayer : Int
    , wordSet : Int
    , teamNames : List String
    , teamBehindStarts : Bool
    , players : Dict.Dict PlayerId Player
    , nextPlayerId : PlayerId
    , phase : Phase
    , history : List Game
    , seed : Random.Seed
    , promptsSeen : Set.Set String
    , theft : Maybe Theft
    , thefts : Int
    , rides : Dict.Dict TeamId Evergreen.V9.Rides.Ride
    , colors : List Evergreen.V9.TeamColor.TeamColor
    }
