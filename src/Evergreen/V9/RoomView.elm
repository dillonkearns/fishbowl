module Evergreen.V9.RoomView exposing (..)

import Evergreen.V9.Awards
import Evergreen.V9.Game
import Evergreen.V9.Hats
import Evergreen.V9.Rides
import Evergreen.V9.Story
import Evergreen.V9.TeamColor
import Evergreen.V9.ThingsView


type alias Mine =
    { id : Evergreen.V9.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V9.Hats.Hat
    , words : List String
    , finalized : Bool
    , stoleAt : Int
    , robbed :
        Maybe
            { by : Evergreen.V9.Game.PlayerId
            , hat : Evergreen.V9.Hats.Hat
            }
    , mayShowOff : Bool
    }


type alias Person =
    { id : Evergreen.V9.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V9.Hats.Hat
    , hatIsNews : Bool
    , hatMoves : Int
    , team : Evergreen.V9.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Evergreen.V9.Awards.Title
    }


type alias Boat =
    { team : Evergreen.V9.Game.TeamId
    , color : Evergreen.V9.TeamColor.TeamColor
    , ride : Maybe Evergreen.V9.Rides.Ride
    , captain : Maybe Evergreen.V9.Game.PlayerId
    , painter : Maybe Evergreen.V9.Game.PlayerId
    , namer : Maybe Evergreen.V9.Game.PlayerId
    , upForGrabs : List Evergreen.V9.Game.Job
    }


type alias Score =
    { team : Evergreen.V9.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , total : Int
    , gained : Int
    , ledBefore : Bool
    }


type alias LastTurnView =
    { team : Evergreen.V9.Game.TeamId
    , player : Maybe Evergreen.V9.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V9.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    , remark : Maybe Evergreen.V9.Awards.Award
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V9.Game.PlayerId
    , team : Evergreen.V9.Game.TeamId
    , clock : Evergreen.V9.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V9.Game.WordId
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
    , upTeam : Evergreen.V9.Game.TeamId
    , suggested : Maybe Evergreen.V9.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , history : List Evergreen.V9.Story.Point
    , moment : Moment
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V9.Game.Mode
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
    , theft : Maybe Evergreen.V9.Game.Theft
    , thefts : Int
    , fleet : List Boat
    , awards : List Evergreen.V9.Awards.Award
    , game : Maybe GameView
    , things : Maybe Evergreen.V9.ThingsView.ThingsView
    }
