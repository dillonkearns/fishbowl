module Evergreen.V16.ThingsView exposing (..)

import Dict
import Evergreen.V16.Things


type alias Mine =
    { id : Evergreen.V16.Things.PlayerId
    , text : String
    , done : Bool
    }


type alias AnswerView =
    { id : Int
    , text : String
    , guessedBy : Maybe Evergreen.V16.Things.PlayerId
    , writtenBy : Maybe Evergreen.V16.Things.PlayerId
    }


type alias Revealed =
    { id : Int
    , text : String
    , writtenBy : Evergreen.V16.Things.PlayerId
    , guessedBy : Evergreen.V16.Things.PlayerId
    , fact : Maybe String
    }


type Slip
    = TheirOwn
    | TheJudges


type alias Round =
    { prompt : String
    , answers : List AnswerView
    , revealed : Maybe Revealed
    , turn : Maybe Evergreen.V16.Things.PlayerId
    , next : Maybe Evergreen.V16.Things.PlayerId
    , stillIn : List Evergreen.V16.Things.PlayerId
    , haul : List Evergreen.V16.Things.PlayerId
    , bonus : Maybe Evergreen.V16.Things.PlayerId
    , slip : Maybe Slip
    , takeBack : Maybe Evergreen.V16.Things.LastTurn
    }


type Moment
    = ChoosingPrompt (List String)
    | WritingAnswers
        { prompt : String
        , mine : List Mine
        , done : List Evergreen.V16.Things.PlayerId
        }
    | ReadingAnswers Round
    | GameOver


type alias ThingsView =
    { round : Int
    , judge : Maybe Evergreen.V16.Things.PlayerId
    , judgeClaimed : Bool
    , judgeHere : Bool
    , points : Dict.Dict Evergreen.V16.Things.PlayerId Int
    , canUndo : Bool
    , undoLosesAnswers : Bool
    , moment : Moment
    }
