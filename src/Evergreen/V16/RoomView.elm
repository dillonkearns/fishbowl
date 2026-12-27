module Evergreen.V16.RoomView exposing (..)

import Evergreen.V16.Awards
import Evergreen.V16.DeepView
import Evergreen.V16.Game
import Evergreen.V16.Hats
import Evergreen.V16.Rides
import Evergreen.V16.Story
import Evergreen.V16.TeamColor
import Evergreen.V16.ThingsView


type alias Mine =
    { id : Evergreen.V16.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V16.Hats.Hat
    , words : List String
    , finalized : Bool
    , stoleAt : Int
    , robbed :
        Maybe
            { by : Evergreen.V16.Game.PlayerId
            , hat : Evergreen.V16.Hats.Hat
            }
    , mayShowOff : Bool
    }


type alias Person =
    { id : Evergreen.V16.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V16.Hats.Hat
    , hatIsNews : Bool
    , hatMoves : Int
    , team : Evergreen.V16.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Evergreen.V16.Awards.Title
    }


type alias Boat =
    { team : Evergreen.V16.Game.TeamId
    , color : Evergreen.V16.TeamColor.TeamColor
    , ride : Maybe Evergreen.V16.Rides.Ride
    , captain : Maybe Evergreen.V16.Game.PlayerId
    , painter : Maybe Evergreen.V16.Game.PlayerId
    , namer : Maybe Evergreen.V16.Game.PlayerId
    , upForGrabs : List Evergreen.V16.Game.Job
    }


type alias Score =
    { team : Evergreen.V16.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , dares : Int
    , total : Int
    , gained : Int
    , fromDares : Int
    , ledBefore : Bool
    }


type alias LastTurnView =
    { team : Evergreen.V16.Game.TeamId
    , player : Maybe Evergreen.V16.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V16.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    , remark : Maybe Evergreen.V16.Awards.Award
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V16.Game.PlayerId
    , team : Evergreen.V16.Game.TeamId
    , clock : Evergreen.V16.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V16.Game.WordId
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
    { from : Evergreen.V16.Game.TeamId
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
    , from : Evergreen.V16.Game.TeamId
    , team : Evergreen.V16.Game.TeamId
    , player : Maybe Evergreen.V16.Game.PlayerId
    }


type alias GameView =
    { round : Int
    , wordsLeft : Int
    , wordsTotal : Int
    , scores : List Score
    , upTeam : Evergreen.V16.Game.TeamId
    , suggested : Maybe Evergreen.V16.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , played :
        Maybe
            { player : Maybe Evergreen.V16.Game.PlayerId
            , team : Evergreen.V16.Game.TeamId
            , words : Int
            }
    , intro : Maybe String
    , history : List Evergreen.V16.Story.Point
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


type alias Crowning =
    { on : Evergreen.V16.Game.PlayerId
    , takes : Bool
    , from :
        Maybe
            { id : Evergreen.V16.Game.PlayerId
            , hat : Maybe Evergreen.V16.Hats.Hat
            }
    , line : String
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V16.Game.Mode
    , serverNow : Int
    , isHost : Bool
    , hostHere : Bool
    , sharedScreen : Bool
    , wordsPerPlayer : Int
    , wordSet : Int
    , teamNames : List String
    , teamBehindStarts : Bool
    , wonBefore : Bool
    , mine : List Mine
    , people : List Person
    , canUndo : Bool
    , theft : Maybe Evergreen.V16.Game.Theft
    , thefts : Int
    , fleet : List Boat
    , awards : List Evergreen.V16.Awards.Award
    , crowning : Maybe Crowning
    , game : Maybe GameView
    , things : Maybe Evergreen.V16.ThingsView.ThingsView
    , deep : Maybe Evergreen.V16.DeepView.DeepView
    , firstTo : Int
    }
