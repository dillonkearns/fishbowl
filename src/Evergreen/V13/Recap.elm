module Evergreen.V13.Recap exposing (..)


type Why
    = Started
    | TurnEnded
    | DareJudged


type alias Recap =
    { why : Why
    , was : List Int
    }
