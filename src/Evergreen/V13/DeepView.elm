module Evergreen.V13.DeepView exposing (..)

import Evergreen.V13.Deep
import Evergreen.V13.Depths


type alias Secret =
    { pair : Evergreen.V13.Depths.Pair
    , at : Int
    }


type alias Score =
    { team : Evergreen.V13.Deep.TeamId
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
    , hider : Maybe Evergreen.V13.Deep.PlayerId
    , team : Evergreen.V13.Deep.TeamId
    , light : Evergreen.V13.Deep.TeamId
    , claimed : Bool
    , secret : Maybe Secret
    , pair : Maybe Evergreen.V13.Depths.Pair
    , diver : Maybe Evergreen.V13.Deep.PlayerId
    , bearer : Maybe Evergreen.V13.Deep.PlayerId
    , mayDive : Bool
    , mayPoint : Bool
    , scores : List Score
    , last : Maybe Evergreen.V13.Deep.Dived
    , canUndo : Bool
    , moment : Moment
    }
