module Evergreen.V16.DeepView exposing (..)

import Evergreen.V16.Deep
import Evergreen.V16.Depths


type alias Secret =
    { pair : Evergreen.V16.Depths.Pair
    , at : Int
    }


type alias Score =
    { team : Evergreen.V16.Deep.TeamId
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
    , hider : Maybe Evergreen.V16.Deep.PlayerId
    , team : Evergreen.V16.Deep.TeamId
    , light : Evergreen.V16.Deep.TeamId
    , claimed : Bool
    , secret : Maybe Secret
    , pair : Maybe Evergreen.V16.Depths.Pair
    , diver : Maybe Evergreen.V16.Deep.PlayerId
    , bearer : Maybe Evergreen.V16.Deep.PlayerId
    , mayDive : Bool
    , mayPoint : Bool
    , scores : List Score
    , last : Maybe Evergreen.V16.Deep.Dived
    , canUndo : Bool
    , moment : Moment
    }
