module Evergreen.V2.RoomView exposing (..)

import Evergreen.V2.Game
import Evergreen.V2.ThingsView


type alias Mine =
    { id : Evergreen.V2.Game.PlayerId
    , name : String
    , emblem : Int
    , words : List String
    , finalized : Bool
    }


type alias Person =
    { id : Evergreen.V2.Game.PlayerId
    , name : String
    , emblem : Int
    , team : Evergreen.V2.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    }


type alias Score =
    { team : Evergreen.V2.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , total : Int
    }


type alias LastTurnView =
    { team : Evergreen.V2.Game.TeamId
    , player : Maybe Evergreen.V2.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V2.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V2.Game.PlayerId
    , team : Evergreen.V2.Game.TeamId
    , clock : Evergreen.V2.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V2.Game.WordId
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
    , upTeam : Evergreen.V2.Game.TeamId
    , suggested : Maybe Evergreen.V2.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , moment : Moment
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V2.Game.Mode
    , serverNow : Int
    , isHost : Bool
    , hostHere : Bool
    , wordsPerPlayer : Int
    , teamNames : List String
    , mine : List Mine
    , people : List Person
    , canUndo : Bool
    , game : Maybe GameView
    , things : Maybe Evergreen.V2.ThingsView.ThingsView
    }
