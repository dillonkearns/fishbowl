module TeamColor exposing (TeamColor(..), all, class, line, name, paint)

{-| What a team's tank is painted. The colors themselves are in `Style.elm`,
picked so that people who can't tell red from green can still tell teams apart.
-}


type TeamColor
    = Coral
    | Lagoon
    | Kelp
    | Moonlight
    | Flamingo
    | Tangerine


{-| New teams get the first one that's free. There are more than the most teams
there can be, so there is always a choice.
-}
all : List TeamColor
all =
    [ Coral, Lagoon, Kelp, Moonlight, Flamingo, Tangerine ]


{-| Also what a team is called until somebody names it.
-}
name : TeamColor -> String
name color =
    case color of
        Coral ->
            "Coral"

        Lagoon ->
            "Lagoon"

        Kelp ->
            "Kelp"

        Moonlight ->
            "Moonlight"

        Flamingo ->
            "Flamingo"

        Tangerine ->
            "Tangerine"


line : TeamColor -> String
line color =
    case color of
        Coral ->
            "Technically an animal."

        Lagoon ->
            "No lifeguard on duty."

        Kelp ->
            "Mostly salad."

        Moonlight ->
            "Handles the tides."

        Flamingo ->
            "It's the shrimp."

        Tangerine ->
            "Fell off a boat."


{-| For anything that belongs to a team of this color.
-}
class : TeamColor -> String
class color =
    "team-" ++ String.toLower (name color)


{-| The color itself, for drawings that need two teams' colors at once.
-}
paint : TeamColor -> String
paint color =
    case color of
        Moonlight ->
            "var(--moon)"

        _ ->
            "var(--" ++ String.toLower (name color) ++ ")"
