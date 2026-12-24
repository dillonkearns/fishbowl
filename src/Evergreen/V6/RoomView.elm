module Evergreen.V6.RoomView exposing (..)

import Evergreen.V6.Awards
import Evergreen.V6.Game
import Evergreen.V6.Hats
import Evergreen.V6.ThingsView


type alias Mine =
    { id : Evergreen.V6.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V6.Hats.Hat
    , words : List String
    , finalized : Bool
    , stoleAt : Int
    , robbed :
        Maybe
            { by : Evergreen.V6.Game.PlayerId
            , hat : Evergreen.V6.Hats.Hat
            }
    }


type alias Person =
    { id : Evergreen.V6.Game.PlayerId
    , name : String
    , emblem : Int
    , hat : Maybe Evergreen.V6.Hats.Hat
    , hatIsNews : Bool
    , hatMoves : Int
    , team : Evergreen.V6.Game.TeamId
    , finalized : Bool
    , here : Bool
    , isHost : Bool
    , wins : Int
    , shows : Int
    , title : Maybe Evergreen.V6.Awards.Title
    }


type alias Score =
    { team : Evergreen.V6.Game.TeamId
    , rounds : List Int
    , corrections : Int
    , total : Int
    , gained : Int
    }


type alias LastTurnView =
    { team : Evergreen.V6.Game.TeamId
    , player : Maybe Evergreen.V6.Game.PlayerId
    , guessed :
        List
            { id : Evergreen.V6.Game.WordId
            , text : String
            }
    , canFix : Bool
    , wordInPlay : Bool
    , sameRound : Bool
    }


type alias TurnView =
    { mine : Bool
    , player : Maybe Evergreen.V6.Game.PlayerId
    , team : Evergreen.V6.Game.TeamId
    , clock : Evergreen.V6.Game.Clock
    , word :
        Maybe
            { id : Evergreen.V6.Game.WordId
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
    , upTeam : Evergreen.V6.Game.TeamId
    , suggested : Maybe Evergreen.V6.Game.PlayerId
    , nextTurnMs : Int
    , last : Maybe LastTurnView
    , moment : Moment
    }


type alias RoomView =
    { code : String
    , mode : Evergreen.V6.Game.Mode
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
    , theft : Maybe Evergreen.V6.Game.Theft
    , thefts : Int
    , awards : List Evergreen.V6.Awards.Award
    , game : Maybe GameView
    , things : Maybe Evergreen.V6.ThingsView.ThingsView
    }
