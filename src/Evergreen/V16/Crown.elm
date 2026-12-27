module Evergreen.V16.Crown exposing (..)


type alias PlayerId =
    Int


type alias Crown =
    { on : PlayerId
    , streak : Int
    }
