module Evergreen.V8.ThingsView exposing (..)

import Dict
import Evergreen.V8.Things


type alias Mine =
    { id : Evergreen.V8.Things.PlayerId
    , text : String
    , done : Bool
    }


type alias AnswerView =
    { id : Int
    , text : String
    , guessedBy : Maybe Evergreen.V8.Things.PlayerId
    , writtenBy : Maybe Evergreen.V8.Things.PlayerId
    }


type alias Revealed =
    { id : Int
    , text : String
    , writtenBy : Evergreen.V8.Things.PlayerId
    , guessedBy : Evergreen.V8.Things.PlayerId
    }


type Moment
    = ChoosingPrompt (List String)
    | WritingAnswers
        { prompt : String
        , mine : List Mine
        , done : List Evergreen.V8.Things.PlayerId
        }
    | ReadingAnswers
        { prompt : String
        , total : Int
        , left : Int
        , answers : List AnswerView
        , revealed : Maybe Revealed
        }
    | GameOver


type alias ThingsView =
    { round : Int
    , judge : Maybe Evergreen.V8.Things.PlayerId
    , judgeClaimed : Bool
    , judgeHere : Bool
    , points : Dict.Dict Evergreen.V8.Things.PlayerId Int
    , canUndo : Bool
    , moment : Moment
    }
