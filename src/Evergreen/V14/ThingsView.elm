module Evergreen.V14.ThingsView exposing (..)

import Dict
import Evergreen.V14.Things


type alias Mine =
    { id : Evergreen.V14.Things.PlayerId
    , text : String
    , done : Bool
    }


type alias AnswerView =
    { id : Int
    , text : String
    , guessedBy : Maybe Evergreen.V14.Things.PlayerId
    , writtenBy : Maybe Evergreen.V14.Things.PlayerId
    }


type alias Revealed =
    { id : Int
    , text : String
    , writtenBy : Evergreen.V14.Things.PlayerId
    , guessedBy : Evergreen.V14.Things.PlayerId
    , fact : Maybe String
    }


type Slip
    = TheirOwn
    | TheJudges


type alias Round =
    { prompt : String
    , answers : List AnswerView
    , revealed : Maybe Revealed
    , turn : Maybe Evergreen.V14.Things.PlayerId
    , next : Maybe Evergreen.V14.Things.PlayerId
    , stillIn : List Evergreen.V14.Things.PlayerId
    , haul : List Evergreen.V14.Things.PlayerId
    , bonus : Maybe Evergreen.V14.Things.PlayerId
    , slip : Maybe Slip
    , takeBack : Maybe Evergreen.V14.Things.LastTurn
    }


type Moment
    = ChoosingPrompt (List String)
    | WritingAnswers
        { prompt : String
        , mine : List Mine
        , done : List Evergreen.V14.Things.PlayerId
        }
    | ReadingAnswers Round
    | GameOver


type alias ThingsView =
    { round : Int
    , judge : Maybe Evergreen.V14.Things.PlayerId
    , judgeClaimed : Bool
    , judgeHere : Bool
    , points : Dict.Dict Evergreen.V14.Things.PlayerId Int
    , canUndo : Bool
    , undoLosesAnswers : Bool
    , moment : Moment
    }
