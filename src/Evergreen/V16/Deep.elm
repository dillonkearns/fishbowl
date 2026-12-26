module Evergreen.V16.Deep exposing (..)

import Dict
import Evergreen.V16.Depths
import Random
import Set


type alias PlayerId =
    Int


type alias TeamId =
    Int


type alias Dived =
    { clue : Int
    , team : TeamId
    , light : TeamId
    , hider : Maybe PlayerId
    , at : Int
    , dive : Int
    , up : Bool
    , points : Int
    , bonus : Int
    , diver : Maybe PlayerId
    , bearer : Maybe PlayerId
    , ms : Maybe Int
    }


type Stage
    = Hiding
    | Diving
        { aim : Int
        , since : Int
        }
    | Pointing
        { dive : Int
        , diver : Maybe PlayerId
        , ms : Maybe Int
        }
    | Found
    | Over


type alias State =
    { clue : Int
    , hider : Maybe PlayerId
    , team : TeamId
    , light : TeamId
    , hiderSession : Maybe String
    , hid : Dict.Dict PlayerId Int
    , pair : Evergreen.V16.Depths.Pair
    , at : Int
    , adjustments : Dict.Dict TeamId Int
    , log : List Dived
    , grabs : Dict.Dict PlayerId Int
    , stage : Stage
    }


type alias Game =
    { state : State
    , history : List State
    , seen : Set.Set String
    , seed : Random.Seed
    }


type Action
    = ClaimHiding
    | ReleaseHiding
    | PickHider PlayerId
    | SetHider PlayerId
    | OtherWords
    | SaidIt
    | PutAway
    | Aim
        { to : Int
        , grabbed : Bool
        }
    | Dive Int
    | Shine Bool
    | NextClue
    | SkipClue
    | DiveAgain
    | AdjustPoints TeamId Int
    | Finish
