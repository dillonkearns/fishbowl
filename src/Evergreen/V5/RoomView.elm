module Evergreen.V5.RoomView exposing (..)

import Evergreen.V5.Awards
import Evergreen.V5.Game
import Evergreen.V5.ThingsView


type alias Mine =
    { id : Evergreen.V5.Game.PlayerId
    , name : String
    , emblem : Int
    , words : List String
    , finalized : Bool
    }


type alias Person =
    { id : Evergreen.V5.Game.PlayerId
    , name : String
    , emblem : Int
    , team : Evergreen.V5.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Evergreen.V5.Awards.Title
    }


type alias Score =
    { team : Evergreen.V5.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , total : Int
    , gained : Int
    }


type alias LastTurnView =
    { team : Evergreen.V5.Game.TeamId
    , player : Maybe Evergreen.V5.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V5.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V5.Game.PlayerId
    , team : Evergreen.V5.Game.TeamId
    , clock : Evergreen.V5.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V5.Game.WordId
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
    , upTeam : Evergreen.V5.Game.TeamId
    , suggested : Maybe Evergreen.V5.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , moment : Moment
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V5.Game.Mode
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
    , awards : List Evergreen.V5.Awards.Award
    , game : Maybe GameView
    , things : Maybe Evergreen.V5.ThingsView.ThingsView
    }
