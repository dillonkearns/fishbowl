module Evergreen.V3.RoomView exposing (..)

import Evergreen.V3.Awards
import Evergreen.V3.Game
import Evergreen.V3.ThingsView


type alias Mine =
    { id : Evergreen.V3.Game.PlayerId
    , name : String
    , emblem : Int
    , words : List String
    , finalized : Bool
    }


type alias Person =
    { id : Evergreen.V3.Game.PlayerId
    , name : String
    , emblem : Int
    , team : Evergreen.V3.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    }


type alias Score =
    { team : Evergreen.V3.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , total : Int
    , gained : Int
    }


type alias LastTurnView =
    { team : Evergreen.V3.Game.TeamId
    , player : Maybe Evergreen.V3.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V3.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V3.Game.PlayerId
    , team : Evergreen.V3.Game.TeamId
    , clock : Evergreen.V3.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V3.Game.WordId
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
    , upTeam : Evergreen.V3.Game.TeamId
    , suggested : Maybe Evergreen.V3.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , awards : List Evergreen.V3.Awards.Award
    , moment : Moment
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V3.Game.Mode
    , serverNow : Int
    , isHost : Bool
    , hostHere : Bool
    , wordsPerPlayer : Int
    , teamNames : List String
    , teamBehindStarts : Bool
    , wonBefore : Bool
    , mine : List Mine
    , people : List Person
    , canUndo : Bool
    , game : Maybe GameView
    , things : Maybe Evergreen.V3.ThingsView.ThingsView
    }
