module Evergreen.V16.Game exposing (..)

import Dict
import Evergreen.V16.Awards
import Evergreen.V16.Crown
import Evergreen.V16.Deep
import Evergreen.V16.Hats
import Evergreen.V16.Rides
import Evergreen.V16.TeamColor
import Evergreen.V16.Things
import Random
import Set


type Mode
    = Fishbowl
    | Things
    | DeepDown


type alias PlayerId =
    Int


type alias TeamId =
    Int


type alias Theft =
    { thief : PlayerId
    , victim : PlayerId
    , hat : Evergreen.V16.Hats.Hat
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
    , title : Maybe Evergreen.V16.Awards.Title
    , hat : Maybe Evergreen.V16.Hats.Hat
    , hatAt : Int
    , hatMoves : Int
    , stoleAt : Int
    , robbed :
        Maybe
            { by : PlayerId
            , hat : Evergreen.V16.Hats.Hat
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
    | LastDare
    | Over


type alias Offer =
    { dare : String
    , points : Int
    , from : TeamId
    }


type alias Taken =
    { dare : String
    , points : Int
    , from : TeamId
    , team : TeamId
    , player : Maybe PlayerId
    , turn : Int
    , round : Int
    , kept : Maybe Bool
    }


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
    , dares : List String
    , offer : Maybe Offer
    , taken : List Taken
    }


type Phase
    = Lobby
    | Playing Game
    | PlayingThings Evergreen.V16.Things.Game
    | PlayingDeep Evergreen.V16.Deep.Game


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
    , crown : Maybe Evergreen.V16.Crown.Crown
    , pairsSeen : Set.Set String
    , firstTo : Int
    , theft : Maybe Theft
    , thefts : Int
    , rides : Dict.Dict TeamId Evergreen.V16.Rides.Ride
    , colors : List Evergreen.V16.TeamColor.TeamColor
    }


type Action
    = ChooseMode Mode
    | SwitchTo Mode
    | InThings Evergreen.V16.Things.Action
    | InDeep Evergreen.V16.Deep.Action
    | SetFirstTo Int
    | Join String Int
    | Rename PlayerId String
    | SetEmblem PlayerId Int
    | SetWord PlayerId Int String
    | Finalize PlayerId
    | Unfinalize PlayerId
    | RemovePlayer PlayerId
    | CarryOnAs PlayerId
    | MovePlayer PlayerId TeamId
    | ShuffleTeams
    | SetTeamCount Int
    | RenameTeam TeamId String
    | LetTeamBehindStart Bool
    | ShowOff PlayerId
    | StealHat PlayerId PlayerId
    | PickRide TeamId Evergreen.V16.Rides.Ride
    | PickColor TeamId Evergreen.V16.TeamColor.TeamColor
    | SetWordsPerPlayer Int
    | StartGame
    | ClaimClues
    | PickClueGiver PlayerId
    | ReleaseClues
    | StartClock
    | OfferDare String Int
    | WithdrawDare
    | TakeDare
    | JudgeDare Bool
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
