module Evergreen.V9.Awards exposing (..)


type Title
    = EvilGenius
    | SlowBurn
    | BuzzerBeater
    | PickyEater
    | OnARoll
    | TheCloser
    | QuickCatch
    | FastestFins
    | MindReader
    | SoftTouch
    | LikeClockwork
    | CleanPlate
    | MostlyHarmless
    | SecretWeapon
    | PokerFace
    | Ghost
    | KnowsTooMuch
    | OpenBook
    | HouseholdName
    | QuickDraw
    | WideNet
    | Bloodhound
    | FashionablyLate
    | HereComesTheJudge
    | HereForTheSnacks
    | ShowPony
    | NoDrama


type alias PlayerId =
    Int


type alias Award =
    { player : PlayerId
    , title : Title
    , count : Int
    , other : Maybe PlayerId
    , word : Maybe String
    }
