module Evergreen.V10.ThingsView exposing (..)

import Dict
import Evergreen.V10.Things


type alias Mine =
    { id : Evergreen.V10.Things.PlayerId
    , text : String
    , done : Bool
    }


type alias AnswerView =
    { id : Int
    , text : String
    , guessedBy : Maybe Evergreen.V10.Things.PlayerId
    , writtenBy : Maybe Evergreen.V10.Things.PlayerId
    }


type alias Revealed =
    { id : Int
    , text : String
    , writtenBy : Evergreen.V10.Things.PlayerId
    , guessedBy : Evergreen.V10.Things.PlayerId
    }


type Moment
    = ChoosingPrompt (List String)
    | WritingAnswers
        { prompt : String
        , mine : List Mine
        , done : List Evergreen.V10.Things.PlayerId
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
    , judge : Maybe Evergreen.V10.Things.PlayerId
    , judgeClaimed : Bool
    , judgeHere : Bool
    , points : Dict.Dict Evergreen.V10.Things.PlayerId Int
    , canUndo : Bool
    , moment : Moment
    }
