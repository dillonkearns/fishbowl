module Evergreen.V8.RoomView exposing (..)

import Evergreen.V8.Awards
import Evergreen.V8.Game
import Evergreen.V8.Hats
import Evergreen.V8.Rides
import Evergreen.V8.Story
import Evergreen.V8.ThingsView


type alias Mine =
    { id : Evergreen.V8.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V8.Hats.Hat
    , words : List String
    , finalized : Bool
    , stoleAt : Int
    , robbed :
        Maybe
            { by : Evergreen.V8.Game.PlayerId
            , hat : Evergreen.V8.Hats.Hat
            }
    , mayShowOff : Bool
    }


type alias Person =
    { id : Evergreen.V8.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V8.Hats.Hat
    , hatIsNews : Bool
    , hatMoves : Int
    , team : Evergreen.V8.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Evergreen.V8.Awards.Title
    }


type alias Boat =
    { team : Evergreen.V8.Game.TeamId
    , captain : Maybe Evergreen.V8.Game.PlayerId
    , ride : Maybe Evergreen.V8.Rides.Ride
    }


type alias Score =
    { team : Evergreen.V8.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , total : Int
    , gained : Int
    , ledBefore : Bool
    }


type alias LastTurnView =
    { team : Evergreen.V8.Game.TeamId
    , player : Maybe Evergreen.V8.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V8.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    , remark : Maybe Evergreen.V8.Awards.Award
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V8.Game.PlayerId
    , team : Evergreen.V8.Game.TeamId
    , clock : Evergreen.V8.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V8.Game.WordId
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
    , upTeam : Evergreen.V8.Game.TeamId
    , suggested : Maybe Evergreen.V8.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , history : List Evergreen.V8.Story.Point
    , moment : Moment
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V8.Game.Mode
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
    , theft : Maybe Evergreen.V8.Game.Theft
    , thefts : Int
    , fleet : List Boat
    , awards : List Evergreen.V8.Awards.Award
    , game : Maybe GameView
    , things : Maybe Evergreen.V8.ThingsView.ThingsView
    }
