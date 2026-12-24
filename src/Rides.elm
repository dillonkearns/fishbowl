module Rides exposing (Ride(..), all, line, name)

{-| What a team gets about in. The first person on the team to finish their
words is its captain, and picks one. They are drawn in `Vessel.elm`.
-}


type Ride
    = PirateShip
    | Submarine
    | Canoe
    | Bathtub
    | Couch


{-| One more than the most teams there can be, so there is always a choice.
-}
all : List Ride
all =
    [ PirateShip, Submarine, Canoe, Bathtub, Couch ]


name : Ride -> String
name ride =
    case ride of
        PirateShip ->
            "Pirate ship"

        Submarine ->
            "Submarine"

        Canoe ->
            "Canoe"

        Bathtub ->
            "Bathtub"

        Couch ->
            "Couch"


line : Ride -> String
line ride =
    case ride of
        PirateShip ->
            "Mostly paperwork."

        Submarine ->
            "The screen door was a mistake."

        Canoe ->
            "Everyone is steering."

        Bathtub ->
            "Still warm."

        Couch ->
            "Found it like this."
