module Evergreen.V12.RoomView exposing (..)

import Evergreen.V12.Awards
import Evergreen.V12.DeepView
import Evergreen.V12.Game
import Evergreen.V12.Hats
import Evergreen.V12.Rides
import Evergreen.V12.Story
import Evergreen.V12.TeamColor
import Evergreen.V12.ThingsView


type alias Mine =
    { id : Evergreen.V12.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V12.Hats.Hat
    , words : List String
    , finalized : Bool
    , stoleAt : Int
    , robbed :
        Maybe
            { by : Evergreen.V12.Game.PlayerId
            , hat : Evergreen.V12.Hats.Hat
            }
    , mayShowOff : Bool
    }


type alias Person =
    { id : Evergreen.V12.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V12.Hats.Hat
    , hatIsNews : Bool
    , hatMoves : Int
    , team : Evergreen.V12.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Evergreen.V12.Awards.Title
    }


type alias Boat =
    { team : Evergreen.V12.Game.TeamId
    , color : Evergreen.V12.TeamColor.TeamColor
    , ride : Maybe Evergreen.V12.Rides.Ride
    , captain : Maybe Evergreen.V12.Game.PlayerId
    , painter : Maybe Evergreen.V12.Game.PlayerId
    , namer : Maybe Evergreen.V12.Game.PlayerId
    , upForGrabs : List Evergreen.V12.Game.Job
    }


type alias Score =
    { team : Evergreen.V12.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , dares : Int
    , total : Int
    , gained : Int
    , fromDares : Int
    , ledBefore : Bool
    }


type alias LastTurnView =
    { team : Evergreen.V12.Game.TeamId
    , player : Maybe Evergreen.V12.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V12.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    , remark : Maybe Evergreen.V12.Awards.Award
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V12.Game.PlayerId
    , team : Evergreen.V12.Game.TeamId
    , clock : Evergreen.V12.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V12.Game.WordId
            , text : String
            }
    , canUndoGuess : Bool
    }


type Moment
    = BetweenTurns
    | GettingReady TurnView
    | Guessing TurnView
    | BetweenRounds TurnView
    | SettlingTheLastDare
    | GameOver


type alias DareTable =
    { from : Evergreen.V12.Game.TeamId
    , options : List String
    , mayOffer : Bool
    , offer :
        Maybe
            { text : String
            , points : Int
            }
    }


type alias Dare =
    { text : String
    , points : Int
    , from : Evergreen.V12.Game.TeamId
    , team : Evergreen.V12.Game.TeamId
    , player : Maybe Evergreen.V12.Game.PlayerId
    }


type alias GameView =
    { round : Int
    , wordsLeft : Int
    , wordsTotal : Int
    , scores : List Score
    , upTeam : Evergreen.V12.Game.TeamId
    , suggested : Maybe Evergreen.V12.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , played :
        Maybe
            { player : Maybe Evergreen.V12.Game.PlayerId
            , team : Evergreen.V12.Game.TeamId
            , words : Int
            }
    , intro : Maybe String
    , history : List Evergreen.V12.Story.Point
    , moment : Moment
    , dares : Maybe DareTable
    , dareInPlay : Maybe Dare
    , toJudge : Maybe Dare
    , judged :
        Maybe
            { dare : Dare
            , kept : Bool
            }
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V12.Game.Mode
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
    , theft : Maybe Evergreen.V12.Game.Theft
    , thefts : Int
    , fleet : List Boat
    , awards : List Evergreen.V12.Awards.Award
    , game : Maybe GameView
    , things : Maybe Evergreen.V12.ThingsView.ThingsView
    , deep : Maybe Evergreen.V12.DeepView.DeepView
    , firstTo : Int
    }
