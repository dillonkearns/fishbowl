module Deep exposing
    ( Action(..)
    , Dived
    , Game
    , PlayerId
    , Stage(..)
    , State
    , TeamId
    , apply
    , canStart
    , deepest
    , divers
    , hands
    , leaders
    , pointsFor
    , regroup
    , shallowest
    , start
    , total
    , undo
    , wins
    )

{-| The rules of Deep Down. Somebody hides at a depth between two opposites and
gives one clue. Their team chooses where to dive, then the other team chooses
which way to point the flashlight. One team's job settles how close it was, and
the other's which way it was off.

Like the other games, there are no dead ends: a host can do either team's job.

-}

import Depths exposing (Pair)
import Dict exposing (Dict)
import Random
import Random.List
import Set exposing (Set)


type alias PlayerId =
    Int


type alias TeamId =
    Int


type alias Game =
    { state : State
    , history : List State

    -- The top word of each pair this room has had.
    , seen : Set String
    , seed : Random.Seed
    }


{-| Everything that undo brings back. `team` is the one diving, and `light` the
one with the flashlight.
-}
type alias State =
    { clue : Int
    , hider : Maybe PlayerId
    , team : TeamId
    , light : TeamId

    -- The one phone that gets to see the depth. Nobody's until it is claimed.
    , hiderSession : Maybe String
    , hid : Dict PlayerId Int
    , pair : Pair

    -- How deep they are hiding, in metres.
    , at : Int
    , adjustments : Dict TeamId Int
    , log : List Dived

    -- Times each person has taken hold of the depth to move it.
    , grabs : Dict PlayerId Int
    , stage : Stage
    }


type Stage
    = Hiding
    | Diving { aim : Int, since : Int }
    | Pointing { dive : Int, diver : Maybe PlayerId, ms : Maybe Int }
    | -- The latest dive is the first in the log.
      Found
    | Over


{-| How one clue went. `diver` and `bearer` pressed the buttons, when it was
somebody on the team and not a host helping out.
-}
type alias Dived =
    { clue : Int
    , team : TeamId
    , light : TeamId
    , hider : Maybe PlayerId
    , at : Int
    , dive : Int
    , up : Bool
    , points : Int
    , bonus : Int
    , diver : Maybe PlayerId
    , bearer : Maybe PlayerId
    , ms : Maybe Int
    }


type Action
    = ClaimHiding
    | ReleaseHiding
    | PickHider PlayerId
    | SetHider PlayerId
    | OtherWords
    | SaidIt
    | PutAway
    | Aim { to : Int, grabbed : Bool }
    | Dive Int
    | Shine Bool
    | NextClue
    | SkipClue
    | DiveAgain
    | AdjustPoints TeamId Int
    | Finish


type alias Players p =
    Dict PlayerId { p | session : String, team : TeamId }


type alias Context p =
    { now : Int, session : String, isHost : Bool, players : Players p, firstTo : Int }


{-| Nobody hides or dives closer to the surface or the sea floor than this.
-}
shallowest : Int
shallowest =
    15


deepest : Int
deepest =
    85


{-| What a dive is worth, from how many metres off it was.
-}
pointsFor : Int -> Int
pointsFor miss =
    if abs miss <= 3 then
        4

    else if abs miss <= 9 then
        3

    else if abs miss <= 15 then
        2

    else
        0


{-| Everybody who can do a team's job: anybody on it but the hider. When that is
nobody, because people have left, anybody else in the room can.
-}
hands : TeamId -> Maybe PlayerId -> Players p -> List PlayerId
hands team hider players =
    let
        others =
            Dict.remove (Maybe.withDefault -1 hider) players

        teammates =
            Dict.filter (\_ p -> p.team == team) others
    in
    Dict.keys
        (if Dict.isEmpty teammates then
            others

         else
            teammates
        )


{-| Somebody has to hide and somebody else has to look, so every team that has
anybody on it needs two.
-}
canStart : List { p | team : TeamId } -> Bool
canStart people =
    let
        sizes =
            List.range 0 3
                |> List.map (\team -> List.length (List.filter (\p -> p.team == team) people))
                |> List.filter ((<) 0)
    in
    List.length sizes >= 2 && List.all ((<=) 2) sizes


start : Set String -> Random.Seed -> Players p -> Game
start seen seed players =
    let
        team =
            nextTeam -1 players
    in
    { state =
        { clue = 1
        , hider = nextHider team players Dict.empty
        , team = team
        , light = nextTeam team players
        , hiderSession = Nothing
        , hid = Dict.empty
        , pair = { top = "", bottom = "" }
        , at = 40
        , adjustments = Dict.empty
        , log = []
        , grabs = Dict.empty
        , stage = Hiding
        }
    , history = []
    , seen = seen
    , seed = seed
    }
        |> hideSomewhere


apply : Context p -> Action -> Game -> Game
apply { now, session, isHost, players, firstTo } action game =
    let
        state =
            game.state

        asHost change =
            if isHost then
                change

            else
                game

        asHider change =
            if isHost || state.hiderSession == Just session then
                change

            else
                game

        set next =
            { game | state = next }

        after next =
            let
                remembered =
                    remember game
            in
            { remembered | state = next }

        -- Whoever is holding this phone, if they are on the team whose job it is.
        mine team =
            Dict.filter (\id p -> p.session == session && p.team == team && Just id /= state.hider) players
                |> Dict.keys
                |> List.head

        owns id =
            Maybe.map .session (Dict.get id players) == Just session

        asTeam team change =
            if isHost || (state.hiderSession /= Just session && List.any owns (hands team state.hider players)) then
                change

            else
                game
    in
    case action of
        ClaimHiding ->
            if state.stage /= Hiding then
                game

            else if state.hiderSession == Nothing || isHost then
                set { state | hiderSession = Just session }

            else
                game

        ReleaseHiding ->
            if state.stage == Hiding && state.hiderSession /= Nothing then
                asHider (hideSomewhere (set { state | hiderSession = Nothing }))

            else
                game

        PickHider id ->
            if state.stage == Hiding && state.hiderSession == Nothing && Maybe.map .team (Dict.get id players) == Just state.team then
                set { state | hider = Just id }

            else
                game

        SetHider id ->
            case ( state.stage, Dict.get id players ) of
                ( Over, _ ) ->
                    game

                ( _, Nothing ) ->
                    game

                ( stage, Just player ) ->
                    let
                        fresh change =
                            { change
                                | hider = Just id
                                , team = player.team
                                , light =
                                    if player.team == state.light then
                                        -- A swap, so that nobody's go is skipped.
                                        state.team

                                    else
                                        nextTeam player.team players
                                , hiderSession = Nothing
                                , stage = Hiding
                            }
                    in
                    asHost
                        (hideSomewhere
                            (if stage == Hiding then
                                set (fresh state)

                             else
                                after (fresh (settled state))
                            )
                        )

        OtherWords ->
            if state.stage == Hiding then
                asHider (hideSomewhere game)

            else
                game

        SaidIt ->
            if state.stage == Hiding && state.hiderSession /= Nothing then
                asHider (after { state | stage = Diving { aim = (shallowest + deepest) // 2, since = now } })

            else
                game

        PutAway ->
            case state.stage of
                Diving _ ->
                    asHider (set { state | hiderSession = Nothing })

                Pointing _ ->
                    asHider (set { state | hiderSession = Nothing })

                _ ->
                    game

        Aim { to, grabbed } ->
            case state.stage of
                Diving diving ->
                    asTeam state.team
                        (set
                            { state
                                | stage = Diving { diving | aim = inWater to }
                                , grabs =
                                    case ( grabbed, mine state.team ) of
                                        ( True, Just id ) ->
                                            count id 1 state.grabs

                                        _ ->
                                            state.grabs
                            }
                        )

                _ ->
                    game

        Dive to ->
            case state.stage of
                Diving { since } ->
                    asTeam state.team (after { state | stage = Pointing { dive = inWater to, diver = mine state.team, ms = Just (max 0 (now - since)) } })

                _ ->
                    game

        Shine up ->
            case state.stage of
                Pointing { dive, diver, ms } ->
                    let
                        points =
                            pointsFor (dive - state.at)

                        result =
                            { clue = state.clue
                            , team = state.team
                            , light = state.light
                            , hider = state.hider
                            , at = state.at
                            , dive = dive
                            , up = up
                            , points = points
                            , bonus =
                                if points < 4 && up == (state.at < dive) then
                                    1

                                else
                                    0
                            , diver = diver
                            , bearer = mine state.light
                            , ms = ms
                            }
                    in
                    asTeam state.light (after { state | log = result :: state.log, stage = Found, hiderSession = Nothing })

                _ ->
                    game

        NextClue ->
            if state.stage /= Found || not (isHost || (Dict.values players |> List.any (\p -> p.session == session))) then
                game

            else if wins firstTo (List.map (\team -> total team state) (List.range 0 3)) then
                after { state | stage = Over }

            else
                nextClue players (remember game)

        SkipClue ->
            case state.stage of
                Over ->
                    game

                _ ->
                    asHost (nextClue players (remember game))

        DiveAgain ->
            case state.stage of
                Pointing { dive } ->
                    asHost (after { state | stage = Diving { aim = dive, since = now } })

                _ ->
                    game

        AdjustPoints team delta ->
            asHost (after { state | adjustments = count team delta state.adjustments })

        Finish ->
            if state.stage == Over then
                game

            else
                asHost (after { state | stage = Over, hiderSession = Nothing })


inWater : Int -> Int
inWater =
    clamp shallowest deepest


count : comparable -> Int -> Dict comparable Int -> Dict comparable Int
count key delta =
    Dict.update key (Maybe.withDefault 0 >> (+) delta >> Just)



-- TURNS


{-| The next team round that has anybody on it.
-}
nextTeam : TeamId -> Players p -> TeamId
nextTeam team players =
    List.range 1 4
        |> List.map (\step -> modBy 4 (team + step))
        |> List.filter (\one -> List.any (\p -> p.team == one) (Dict.values players))
        |> List.head
        |> Maybe.withDefault 0


{-| Whoever on the team has hidden the least, in the order people joined.
-}
nextHider : TeamId -> Players p -> Dict PlayerId Int -> Maybe PlayerId
nextHider team players hid =
    Dict.filter (\_ p -> p.team == team) players
        |> Dict.keys
        |> List.sortBy (\id -> ( Dict.get id hid |> Maybe.withDefault 0, id ))
        |> List.head


{-| Everybody who could dive or carry the flashlight, whoever has been waiting
longest first.
-}
divers : { team : TeamId, clue : Int, except : Maybe PlayerId } -> Players p -> List PlayerId
divers { team, clue, except } players =
    let
        ready =
            Dict.filter (\id p -> p.team == team && Just id /= except) players |> Dict.keys

        turn =
            modBy (max 1 (List.length ready)) (clue // 2)
    in
    List.drop turn ready ++ List.take turn ready


{-| Once a clue has been given, whoever gave it has had their go.
-}
settled : State -> State
settled state =
    { state
        | clue = state.clue + 1
        , hid =
            case state.hider of
                Just id ->
                    count id 1 state.hid

                Nothing ->
                    state.hid
    }


nextClue : Players p -> Game -> Game
nextClue players game =
    let
        state =
            settled game.state

        team =
            nextTeam state.team players
    in
    hideSomewhere
        { game
            | state =
                { state
                    | team = team
                    , light = nextTeam team players
                    , hider = nextHider team players state.hid
                    , hiderSession = Nothing
                    , stage = Hiding
                }
        }


{-| Words this room hasn't had, and a new depth.
-}
hideSomewhere : Game -> Game
hideSomewhere game =
    let
        state =
            game.state

        others =
            List.filter ((/=) state.pair) Depths.all

        unseen =
            List.filter (\pair -> not (Set.member pair.top game.seen)) others

        ( ( picked, _ ), afterPair ) =
            Random.step
                (Random.List.choose
                    (if List.isEmpty unseen then
                        others

                     else
                        unseen
                    )
                )
                game.seed

        ( at, seed ) =
            Random.step (Random.int shallowest deepest) afterPair

        next =
            Maybe.withDefault state.pair picked
    in
    { game | seed = seed, seen = Set.insert next.top game.seen, state = { state | pair = next, at = at } }


{-| People have left or changed teams. Whoever is about to hide has to be on the
team that's up, and both jobs need a team with somebody on it.
-}
regroup : Players p -> Game -> Game
regroup players game =
    let
        state =
            game.state

        hasAnybody one =
            List.any (\p -> p.team == one) (Dict.values players)

        team =
            if state.stage == Hiding && not (hasAnybody state.team) then
                nextTeam state.team players

            else
                state.team

        light =
            if state.light /= team && hasAnybody state.light then
                state.light

            else
                nextTeam team players

        hiderIsReady =
            state.hider /= Nothing && (state.hider |> Maybe.andThen (\id -> Dict.get id players) |> Maybe.map .team) == Just team

        next =
            { state | team = team, light = light }
    in
    if state.stage == Found || state.stage == Over then
        game

    else if state.stage == Hiding && not hiderIsReady then
        hideSomewhere { game | state = { next | hider = nextHider team players state.hid, hiderSession = Nothing } }

    else
        { game | state = next }



-- SCORE


total : TeamId -> State -> Int
total team state =
    List.map
        (\dive ->
            if dive.team == team then
                dive.points

            else if dive.light == team then
                dive.bonus

            else
                0
        )
        state.log
        |> List.sum
        |> (+) (Dict.get team state.adjustments |> Maybe.withDefault 0)


{-| The team in front, or all of them when it's level.
-}
leaders : State -> List TeamId
leaders state =
    let
        totals =
            List.range 0 3 |> List.map (\team -> ( team, total team state ))

        best =
            List.map Tuple.second totals |> List.maximum |> Maybe.withDefault 0
    in
    List.filter (\( _, points ) -> points == best && best > 0) totals |> List.map Tuple.first


{-| Somebody has enough points, and nobody else has as many.
-}
wins : Int -> List Int -> Bool
wins firstTo totals =
    let
        best =
            List.maximum totals |> Maybe.withDefault 0
    in
    best >= firstTo && List.length (List.filter ((==) best) totals) == 1



-- UNDO


remember : Game -> Game
remember game =
    { game | history = List.take 60 (game.state :: game.history) }


{-| Step back once. The depth stays with whichever phone has it now, unless the
clue is a different one.
-}
undo : Game -> Game
undo game =
    case game.history of
        [] ->
            game

        previous :: older ->
            { game
                | history = older
                , state =
                    if previous.clue == game.state.clue && game.state.stage /= Found && game.state.stage /= Over then
                        { previous | hiderSession = game.state.hiderSession }

                    else
                        previous
            }
