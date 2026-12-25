module Evergreen.V10.DeepView exposing (..)

import Evergreen.V10.Deep
import Evergreen.V10.Depths


type alias Secret =
    { pair : Evergreen.V10.Depths.Pair
    , at : Int
    }


type alias Score =
    { team : Evergreen.V10.Deep.TeamId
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
    , hider : Maybe Evergreen.V10.Deep.PlayerId
    , team : Evergreen.V10.Deep.TeamId
    , light : Evergreen.V10.Deep.TeamId
    , claimed : Bool
    , secret : Maybe Secret
    , pair : Maybe Evergreen.V10.Depths.Pair
    , diver : Maybe Evergreen.V10.Deep.PlayerId
    , bearer : Maybe Evergreen.V10.Deep.PlayerId
    , mayDive : Bool
    , mayPoint : Bool
    , scores : List Score
    , last : Maybe Evergreen.V10.Deep.Dived
    , canUndo : Bool
    , moment : Moment
    }
