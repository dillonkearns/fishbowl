module Evergreen.V14.DeepView exposing (..)

import Evergreen.V14.Deep
import Evergreen.V14.Depths


type alias Secret =
    { pair : Evergreen.V14.Depths.Pair
    , at : Int
    }


type alias Score =
    { team : Evergreen.V14.Deep.TeamId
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
    , hider : Maybe Evergreen.V14.Deep.PlayerId
    , team : Evergreen.V14.Deep.TeamId
    , light : Evergreen.V14.Deep.TeamId
    , claimed : Bool
    , secret : Maybe Secret
    , pair : Maybe Evergreen.V14.Depths.Pair
    , diver : Maybe Evergreen.V14.Deep.PlayerId
    , bearer : Maybe Evergreen.V14.Deep.PlayerId
    , mayDive : Bool
    , mayPoint : Bool
    , scores : List Score
    , last : Maybe Evergreen.V14.Deep.Dived
    , canUndo : Bool
    , moment : Moment
    }
