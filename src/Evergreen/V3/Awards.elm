module Evergreen.V3.Awards exposing (..)

import Evergreen.V3.Game


type Award
    = MindReader
        { players : List Evergreen.V3.Game.PlayerId
        , words : Int
        }
    | FastestFins
        { players : List Evergreen.V3.Game.PlayerId
        , words : Int
        }
    | BottomOfTheBowl
        { word : String
        , by : Evergreen.V3.Game.PlayerId
        , ms : Int
        }
    | QuickCatch
        { word : String
        , by : Evergreen.V3.Game.PlayerId
        , ms : Int
        }
