module Hats exposing (Hat(..), Look, all, homeOf, name, own)

{-| What people wear. All but the crown get stolen in the lobby, and the crown can
only be won (see `Crown.elm`). How they are drawn, and how each one
sits on each head, is in `Creature.elm`.
-}


type Hat
    = Bowler
    | Beret
    | Stetson
    | FlatCap
    | Beanie
    | CaptainsCap
    | SantaHat
    | PirateHat
    | Crown


{-| A creature and what is on its head right now.
-}
type alias Look =
    { emblem : Int, hat : Maybe Hat }


{-| The ones that can be stolen, or come out of the bowl.
-}
all : List Hat
all =
    [ Bowler, Beret, Stetson, FlatCap, Beanie, CaptainsCap, SantaHat, PirateHat ]


name : Hat -> String
name hat =
    case hat of
        Bowler ->
            "bowler"

        Beret ->
            "beret"

        Stetson ->
            "stetson"

        FlatCap ->
            "flat cap"

        Beanie ->
            "beanie"

        CaptainsCap ->
            "captain's cap"

        SantaHat ->
            "Santa hat"

        PirateHat ->
            "pirate hat"

        Crown ->
            "crown"


{-| The hat a creature turns up in. The others have hair, a horn or something
else going on up there.
-}
homeOf : Int -> Maybe Hat
homeOf emblem =
    case emblem of
        1 ->
            Just Bowler

        2 ->
            Just Beret

        4 ->
            Just Stetson

        5 ->
            Just FlatCap

        7 ->
            Just Beanie

        12 ->
            Just CaptainsCap

        16 ->
            Just SantaHat

        17 ->
            Just SantaHat

        18 ->
            Just SantaHat

        19 ->
            Just PirateHat

        _ ->
            Nothing


{-| A creature the way it normally looks.
-}
own : Int -> Look
own emblem =
    { emblem = emblem, hat = homeOf emblem }
