module Evergreen.V5.Game exposing (..)

import Dict
import Evergreen.V5.Awards
import Evergreen.V5.Things
import Random
import Set


type Mode
    = Fishbowl
    | Things


type alias PlayerId =
    Int


type alias TeamId =
    Int


type alias WordId =
    Int


type Clock
    = Running Int
    | Paused Int


type Action
    = ChooseMode Mode
    | SwitchGame
    | InThings Evergreen.V5.Things.Action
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
    , cluesGiven : Int
    , wins : Int
    , shows : Int
    , showedAt : Int
    , title : Maybe Evergreen.V5.Awards.Title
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
    | PlayingThings Evergreen.V5.Things.Game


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
    }
