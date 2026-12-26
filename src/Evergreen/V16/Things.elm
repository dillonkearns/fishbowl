module Evergreen.V16.Things exposing (..)

import Dict
import Random
import Set


type alias PlayerId =
    Int


type LastTurn
    = PointOf PlayerId
    | TurnOf PlayerId


type alias Read =
    { round : Int
    , card : Int
    , by : PlayerId
    , guessedBy : Maybe PlayerId
    , place : Int
    , text : Maybe String
    , judge : Bool
    }


type alias WrittenAnswer =
    { text : String
    , done : Bool
    }


type alias Answer =
    { id : Int
    , by : PlayerId
    , text : String
    , guessedBy : Maybe PlayerId
    }


type alias Round =
    { prompt : String
    , answers : List Answer
    , latest : Maybe Int
    , turn : Maybe PlayerId
    , haul : List PlayerId
    , bonus : Maybe PlayerId
    , slip : Maybe Int
    }


type Stage
    = Choosing (List String)
    | Writing
        { prompt : String
        , answers : Dict.Dict PlayerId WrittenAnswer
        }
    | Reading Round
    | Over


type alias State =
    { round : Int
    , judge : Maybe PlayerId
    , judgeSession : Maybe String
    , judged : Dict.Dict PlayerId Int
    , points : Dict.Dict PlayerId Int
    , log : List Read
    , stage : Stage
    }


type alias Game =
    { state : State
    , history : List State
    , seen : Set.Set String
    , seed : Random.Seed
    }


type Action
    = ClaimJudge
    | ReleaseJudge
    | SetJudge PlayerId
    | PickPrompt String
    | OtherPrompts
    | ChangePrompt
    | UndoPrompt
    | WriteAnswer PlayerId String
    | EditAnswer PlayerId
    | StartReading
    | GuessedRight Int PlayerId
    | GuessedWrong PlayerId
    | SetTurn PlayerId
    | UndoTurn
    | NextPrompt
    | AdjustPoints PlayerId Int
    | Finish
