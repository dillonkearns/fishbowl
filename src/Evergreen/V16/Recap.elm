module Evergreen.V16.Recap exposing (..)


type Why
    = Started
    | TurnEnded
    | DareJudged


type alias Recap =
    { why : Why
    , was : List Int
    }
