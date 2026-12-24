module Evergreen.V2.ThingsView exposing (..)

import Dict
import Evergreen.V2.Things


type alias Mine =
    { id : Evergreen.V2.Things.PlayerId
    , text : String
    , done : Bool
    }


type alias AnswerView =
    { id : Int
    , text : String
    , guessedBy : Maybe Evergreen.V2.Things.PlayerId
    , writtenBy : Maybe Evergreen.V2.Things.PlayerId
    }


type Moment
    = ChoosingPrompt (List String)
    | WritingAnswers
        { prompt : String
        , mine : List Mine
        , done : List Evergreen.V2.Things.PlayerId
        }
    | ReadingAnswers
        { prompt : String
        , total : Int
        , left : Int
        , answers : List AnswerView
        }
    | GameOver


type alias ThingsView =
    { round : Int
    , judge : Maybe Evergreen.V2.Things.PlayerId
    , judgeClaimed : Bool
    , judgeHere : Bool
    , points : Dict.Dict Evergreen.V2.Things.PlayerId Int
    , canUndo : Bool
    , moment : Moment
    }
