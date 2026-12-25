module Evergreen.V12.DeepView exposing (..)

import Evergreen.V12.Deep
import Evergreen.V12.Depths


type alias Secret =
    { pair : Evergreen.V12.Depths.Pair
    , at : Int
    }


type alias Score =
    { team : Evergreen.V12.Deep.TeamId
    , total : Int
    , gained : Int
    , dives : Int
    , lights : Int
    , fixes : Int
    }


type Moment
    = NextUp
    | Choosing
        { aim : Int
        }
    | Lighting
        { dive : Int
        }
    | Revealed
    | GameOver


type alias DeepView =
    { clue : Int
    , firstTo : Int
    , hider : Maybe Evergreen.V12.Deep.PlayerId
    , team : Evergreen.V12.Deep.TeamId
    , light : Evergreen.V12.Deep.TeamId
    , claimed : Bool
    , secret : Maybe Secret
    , pair : Maybe Evergreen.V12.Depths.Pair
    , diver : Maybe Evergreen.V12.Deep.PlayerId
    , bearer : Maybe Evergreen.V12.Deep.PlayerId
    , mayDive : Bool
    , mayPoint : Bool
    , scores : List Score
    , last : Maybe Evergreen.V12.Deep.Dived
    , canUndo : Bool
    , moment : Moment
    }
