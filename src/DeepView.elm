module DeepView exposing (DeepView, Moment(..), Score, Secret, forPhone)

{-| What one phone gets to know about a game of Deep Down. How deep somebody is
hiding goes only to the phone they are hiding on, until the flashlight is on.
-}

import Deep exposing (Dived, PlayerId, Stage(..), TeamId)
import Depths exposing (Pair)
import Dict exposing (Dict)


type alias DeepView =
    { clue : Int
    , firstTo : Int
    , hider : Maybe PlayerId
    , team : TeamId
    , light : TeamId

    -- Some phone has been taken away to hide on.
    , claimed : Bool
    , secret : Maybe Secret

    -- For everybody, once the clue has been said.
    , pair : Maybe Pair

    -- Who to draw in the diving suit, and who with the flashlight.
    , diver : Maybe PlayerId
    , bearer : Maybe PlayerId
    , mayDive : Bool
    , mayPoint : Bool
    , scores : List Score
    , last : Maybe Dived
    , canUndo : Bool
    , moment : Moment
    }


type alias Secret =
    { pair : Pair, at : Int }


{-| `gained` came from the latest dive. The rest say where the total came from.
-}
type alias Score =
    { team : TeamId, total : Int, gained : Int, dives : Int, lights : Int, fixes : Int }


type Moment
    = NextUp
    | Choosing { aim : Int }
    | Lighting { dive : Int }
    | Revealed
    | GameOver


forPhone : { session : String, teams : Int, firstTo : Int } -> Dict PlayerId { p | session : String, team : TeamId } -> Deep.Game -> DeepView
forPhone { session, teams, firstTo } players game =
    let
        state =
            game.state

        hidingHere =
            state.hiderSession == Just session

        onTeam team =
            not hidingHere
                && List.any (\id -> Maybe.map .session (Dict.get id players) == Just session) (Deep.hands team state.hider players)

        last =
            List.head state.log

        upNext team except =
            Deep.divers { team = team, clue = state.clue, except = except } players |> List.head

        -- Somebody who has left since can't be drawn.
        here player =
            Maybe.andThen
                (\id ->
                    if Dict.member id players then
                        Just id

                    else
                        Nothing
                )
                player

        orElse other player =
            case here player of
                Just id ->
                    Just id

                Nothing ->
                    other
    in
    { clue = state.clue
    , firstTo = firstTo
    , hider = state.hider
    , team = state.team
    , light = state.light
    , claimed = state.hiderSession /= Nothing
    , secret =
        if hidingHere then
            Just { pair = state.pair, at = state.at }

        else
            Nothing
    , pair =
        case state.stage of
            Hiding ->
                Nothing

            Over ->
                Nothing

            _ ->
                Just state.pair
    , diver =
        upNext state.team state.hider
            |> (\suggested ->
                    case state.stage of
                        Pointing { diver } ->
                            orElse suggested diver

                        Found ->
                            orElse suggested (Maybe.andThen .diver last)

                        _ ->
                            suggested
               )
    , bearer =
        upNext state.light Nothing
            |> (\suggested ->
                    case state.stage of
                        Found ->
                            orElse suggested (Maybe.andThen .bearer last)

                        _ ->
                            suggested
               )
    , mayDive = onTeam state.team
    , mayPoint = onTeam state.light
    , scores =
        List.range 0 (teams - 1)
            |> List.map
                (\team ->
                    { team = team
                    , total = Deep.total team state
                    , dives = List.filter (\dive -> dive.team == team) state.log |> List.map .points |> List.sum
                    , lights = List.filter (\dive -> dive.light == team) state.log |> List.map .bonus |> List.sum
                    , fixes = Dict.get team state.adjustments |> Maybe.withDefault 0
                    , gained =
                        case last of
                            Just dive ->
                                if dive.team == team then
                                    dive.points

                                else if dive.light == team then
                                    dive.bonus

                                else
                                    0

                            Nothing ->
                                0
                    }
                )
    , last = last
    , canUndo = not (List.isEmpty game.history)
    , moment =
        case state.stage of
            Hiding ->
                NextUp

            Diving { aim } ->
                Choosing { aim = aim }

            Pointing { dive } ->
                Lighting { dive = dive }

            Found ->
                Revealed

            Over ->
                GameOver
    }
