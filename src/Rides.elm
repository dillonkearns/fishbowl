module Rides exposing (Ride(..), all, line, name, names)

{-| What a team gets about in. The first person on the team to finish their
words is its captain, and picks one. They are drawn in `Vessel.elm`.
-}


type Ride
    = PirateShip
    | Submarine
    | Canoe
    | Bathtub
    | Couch
    | SantasSleigh


{-| More than the most teams there can be, so there is always a choice.
-}
all : List Ride
all =
    [ PirateShip, Submarine, Canoe, Bathtub, Couch, SantasSleigh ]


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

        SantasSleigh ->
            "Santa's sleigh"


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

        SantasSleigh ->
            "The reindeer get seasick."


{-| Ideas for what to call a team that rides in one. They are all one of a kind,
because the scoreboard says things like "Plan B needs 2 to catch up".
-}
names : Ride -> List String
names ride =
    case ride of
        PirateShip ->
            [ "SS Paperwork", "The Late Fee", "Plan B" ]

        Submarine ->
            [ "The Screen Door", "Deep Regret", "Low Ceiling" ]

        Canoe ->
            [ "The Wrong Way", "Left, No, Left", "Small Leak" ]

        Bathtub ->
            [ "Bath Night", "The Slow Drain", "Rubber Duck" ]

        Couch ->
            [ "The Damp Cushion", "Nap Captain", "The Spare Room" ]

        SantasSleigh ->
            [ "The Naughty List", "Overnight Shipping", "The Regift" ]
