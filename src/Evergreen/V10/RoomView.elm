module Evergreen.V10.RoomView exposing (..)

import Evergreen.V10.Awards
import Evergreen.V10.DeepView
import Evergreen.V10.Game
import Evergreen.V10.Hats
import Evergreen.V10.Rides
import Evergreen.V10.Story
import Evergreen.V10.TeamColor
import Evergreen.V10.ThingsView


type alias Mine =
    { id : Evergreen.V10.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V10.Hats.Hat
    , words : List String
    , finalized : Bool
    , stoleAt : Int
    , robbed :
        Maybe
            { by : Evergreen.V10.Game.PlayerId
            , hat : Evergreen.V10.Hats.Hat
            }
    , mayShowOff : Bool
    }


type alias Person =
    { id : Evergreen.V10.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V10.Hats.Hat
    , hatIsNews : Bool
    , hatMoves : Int
    , team : Evergreen.V10.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Evergreen.V10.Awards.Title
    }


type alias Boat =
    { team : Evergreen.V10.Game.TeamId
    , color : Evergreen.V10.TeamColor.TeamColor
    , ride : Maybe Evergreen.V10.Rides.Ride
    , captain : Maybe Evergreen.V10.Game.PlayerId
    , painter : Maybe Evergreen.V10.Game.PlayerId
    , namer : Maybe Evergreen.V10.Game.PlayerId
    , upForGrabs : List Evergreen.V10.Game.Job
    }


type alias Score =
    { team : Evergreen.V10.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , total : Int
    , gained : Int
    , ledBefore : Bool
    }


type alias LastTurnView =
    { team : Evergreen.V10.Game.TeamId
    , player : Maybe Evergreen.V10.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V10.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    , remark : Maybe Evergreen.V10.Awards.Award
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V10.Game.PlayerId
    , team : Evergreen.V10.Game.TeamId
    , clock : Evergreen.V10.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V10.Game.WordId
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
    , upTeam : Evergreen.V10.Game.TeamId
    , suggested : Maybe Evergreen.V10.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , history : List Evergreen.V10.Story.Point
    , moment : Moment
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V10.Game.Mode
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
    , theft : Maybe Evergreen.V10.Game.Theft
    , thefts : Int
    , fleet : List Boat
    , awards : List Evergreen.V10.Awards.Award
    , game : Maybe GameView
    , things : Maybe Evergreen.V10.ThingsView.ThingsView
    , deep : Maybe Evergreen.V10.DeepView.DeepView
    , firstTo : Int
    }
