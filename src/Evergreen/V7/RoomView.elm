module Evergreen.V7.RoomView exposing (..)

import Evergreen.V7.Awards
import Evergreen.V7.Game
import Evergreen.V7.Hats
import Evergreen.V7.Story
import Evergreen.V7.ThingsView


type alias Mine =
    { id : Evergreen.V7.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V7.Hats.Hat
    , words : List String
    , finalized : Bool
    , stoleAt : Int
    , robbed :
        Maybe
            { by : Evergreen.V7.Game.PlayerId
            , hat : Evergreen.V7.Hats.Hat
            }
    , mayShowOff : Bool
    }


type alias Person =
    { id : Evergreen.V7.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V7.Hats.Hat
    , hatIsNews : Bool
    , hatMoves : Int
    , team : Evergreen.V7.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Evergreen.V7.Awards.Title
    }


type alias Score =
    { team : Evergreen.V7.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , total : Int
    , gained : Int
    , ledBefore : Bool
    }


type alias LastTurnView =
    { team : Evergreen.V7.Game.TeamId
    , player : Maybe Evergreen.V7.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V7.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    , remark : Maybe Evergreen.V7.Awards.Award
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V7.Game.PlayerId
    , team : Evergreen.V7.Game.TeamId
    , clock : Evergreen.V7.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V7.Game.WordId
            , text : String
            }
    , canUndoGuess : Bool
    }


type Moment
    = BetweenTurns
    | GettingReady TurnView
    | Guessing TurnView
    | BetweenRounds TurnView
    | GameOver


type alias GameView =
    { round : Int
    , wordsLeft : Int
    , wordsTotal : Int
    , scores : List Score
    , upTeam : Evergreen.V7.Game.TeamId
    , suggested : Maybe Evergreen.V7.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , history : List Evergreen.V7.Story.Point
    , moment : Moment
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V7.Game.Mode
    , serverNow : Int
    , isHost : Bool
    , hostHere : Bool
    , wordsPerPlayer : Int
    , wordSet : Int
    , teamNames : List String
    , teamBehindStarts : Bool
    , wonBefore : Bool
    , mine : List Mine
    , people : List Person
    , canUndo : Bool
    , theft : Maybe Evergreen.V7.Game.Theft
    , thefts : Int
    , awards : List Evergreen.V7.Awards.Award
    , game : Maybe GameView
    , things : Maybe Evergreen.V7.ThingsView.ThingsView
    }
