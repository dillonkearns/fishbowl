module Recap exposing (Moment(..), Recap, Scores, Why(..), arrivals, begins, closeUp, goesOn, leader, momentAfter, news, scores, shownAt, sounds, stands)

{-| What the shared screen makes of the score after a turn: a close-up of the
race, one point at a time, then whoever is up next. This is the timing and the
words. The drawing is in `RecapScreen.elm`.
-}

import Game exposing (TeamId)
import RoomView exposing (RoomView)
import Sounds exposing (Sound(..))


{-| Every team's points, before and after, in the order of the teams.
-}
type alias Scores =
    { was : List Int, now : List Int }


type Why
    = Started
    | TurnEnded
    | DareJudged


{-| `was` is the score before whatever just happened. The score since then comes
from the room, so that a word added at the buzzer still counts.
-}
type alias Recap =
    { why : Why, was : List Int }


type Moment
    = Racing (List Int)
    | Landed
    | WalkingUp
    | Done



-- WHEN IT HAPPENS


{-| Whether a change to the room is worth stopping to look at.
-}
begins : RoomView -> RoomView -> Maybe Recap
begins before after_ =
    case ( before.game, after_.game ) of
        ( Nothing, Just game ) ->
            if before.code == after_.code && game.moment == RoomView.BetweenTurns then
                Just { why = Started, was = totals game }

            else
                Nothing

        ( Just old, Just game ) ->
            if isGuessing old && goesOn after_ then
                Just
                    { why = TurnEnded
                    , was =
                        case game.played of
                            Just { team, words } ->
                                totals game
                                    |> List.indexedMap
                                        (\i total ->
                                            if i == team then
                                                total - words

                                            else
                                                total
                                        )

                            Nothing ->
                                totals game
                    }

            else if old.toJudge /= Nothing && game.judged /= Nothing && goesOn before && goesOn after_ && totals old /= totals game then
                Just { why = DareJudged, was = totals old }

            else
                Nothing

        _ ->
            Nothing


{-| Starting the next turn cuts it short, and so does anything else happening.
-}
goesOn : RoomView -> Bool
goesOn room =
    case Maybe.map .moment room.game of
        Just RoomView.BetweenTurns ->
            True

        Just (RoomView.BetweenRounds turn) ->
            -- Whoever is giving clues has their own screen.
            not turn.mine

        Just RoomView.SettlingTheLastDare ->
            True

        _ ->
            False


isGuessing : RoomView.GameView -> Bool
isGuessing game =
    case game.moment of
        RoomView.Guessing _ ->
            True

        _ ->
            False


totals : RoomView.GameView -> List Int
totals =
    .scores >> List.map .total


scores : RoomView -> Recap -> Scores
scores room { was } =
    { was = was, now = room.game |> Maybe.map totals |> Maybe.withDefault was }



-- WHAT HAPPENED


{-| The team in front by itself.
-}
leader : List Int -> Maybe TeamId
leader all =
    let
        best =
            List.maximum all
    in
    case List.indexedMap Tuple.pair all |> List.filter (\( _, total ) -> Just total == best) of
        [ ( team, _ ) ] ->
            Just team

        _ ->
            Nothing


of_ : TeamId -> List Int -> Int
of_ team all =
    List.drop team all |> List.head |> Maybe.withDefault 0


{-| Whoever gained the most, if anybody did.
-}
mover : Scores -> Maybe TeamId
mover { was, now } =
    List.map2 (-) now was
        |> List.indexedMap Tuple.pair
        |> List.filter (\( _, gain ) -> gain > 0)
        |> List.sortBy (\( team, gain ) -> ( -gain, team ))
        |> List.head
        |> Maybe.map Tuple.first


news : (TeamId -> String) -> Scores -> { headline : String, detail : String }
news name { was, now } =
    let
        say headline =
            { headline = headline, detail = "" }

        level =
            String.fromInt (List.maximum now |> Maybe.withDefault 0) ++ " each"

        about team headline =
            { headline = name team ++ headline, detail = stands name now team |> Maybe.withDefault "" }
    in
    case mover { was = was, now = now } of
        Just team ->
            if leader now == Just team then
                about team
                    (if leader was == Just team then
                        " pulls away"

                     else
                        " takes the lead"
                    )

            else if Just (of_ team now) == List.maximum now then
                { headline = name team ++ " draws level", detail = level }

            else
                case
                    List.indexedMap Tuple.pair now
                        |> List.filter (\( other, total ) -> of_ other was >= of_ team was && total < of_ team now && other /= team)
                        |> List.sortBy (Tuple.second >> negate)
                of
                    ( passed, _ ) :: _ ->
                        about team (" passes " ++ name passed)

                    [] ->
                        about team " closes in"

        Nothing ->
            case leader now of
                Just team ->
                    about team " still leads"

                Nothing ->
                    if List.all ((==) 0) now then
                        say "Nobody's moved yet"

                    else
                        { headline = "Still level at the top", detail = level }


{-| Where a team is, next to the leader, or next to second place if it leads.
-}
stands : (TeamId -> String) -> List Int -> TeamId -> Maybe String
stands name all team =
    let
        mine =
            of_ team all

        others =
            List.indexedMap Tuple.pair all
                |> List.filter (\( other, _ ) -> other /= team)
                |> List.sortBy (\( other, total ) -> ( -total, other ))
    in
    case others of
        ( rival, best ) :: _ ->
            if List.all ((==) 0) all then
                Nothing

            else if mine > best then
                Just (String.fromInt (mine - best) ++ " ahead of " ++ name rival)

            else if mine == best then
                Just ("Level with " ++ name rival)

            else
                Just (String.fromInt (best - mine) ++ " behind " ++ name rival)

        [] ->
            Nothing



-- THE RACE


{-| Everybody's points after this many steps. A step is one point.
-}
after : Int -> Scores -> List Int
after step { was, now } =
    List.map2 (\from to -> from + clamp -step step (to - from)) was now


steps : Scores -> Int
steps { was, now } =
    List.map2 (\from to -> abs (to - from)) was now |> List.maximum |> Maybe.withDefault 0


{-| When each point lands, from when the boats set off. The one that puts a new
team in front is made to wait.
-}
arrivals : Scores -> List Int
arrivals points =
    let
        count =
            steps points

        stepMs =
            clamp 160 520 (3200 // max 1 count)

        inFront =
            leader points.was

        overtakes step =
            inFront
                /= Nothing
                && leader (after step points)
                /= Nothing
                && leader (after step points)
                /= inFront

        held =
            List.range 1 count |> List.filter overtakes |> List.head

        wait step =
            case held of
                Just big ->
                    if step >= big then
                        suspenseMs

                    else
                        0

                Nothing ->
                    0
    in
    List.range 1 count |> List.map (\step -> step * stepMs + wait step)


suspenseMs : Int
suspenseMs =
    900


shownAt : Int -> Scores -> List Int
shownAt passed points =
    after (List.length (List.filter (\at -> at <= passed) (arrivals points))) points


{-| How far along the water each score is. The race between turns shows the
whole game, where one point can be too small to see. This one only shows the
stretch the boats are on.
-}
closeUp : Scores -> { at : Int -> Float, buoys : List Int }
closeUp { was, now } =
    let
        low =
            List.minimum (was ++ now) |> Maybe.withDefault 0

        start =
            if low <= 2 then
                min 0 low

            else
                low - 1

        span =
            max 9 ((List.maximum (was ++ now) |> Maybe.withDefault 0) - start)
    in
    { at = \score -> toFloat (score - start) / toFloat span
    , buoys =
        List.range (start + 1) (start + span)
            |> List.filter (\score -> span <= 14 || modBy 5 score == 0)
    }



-- THE TIMING


{-| Time to look up, and for the buzzer to finish.
-}
openMs : Int
openMs =
    1500


landedMs : Int
landedMs =
    3200


walkUpMs : Int
walkUpMs =
    4800


{-| When the news comes, and when the next person does. With a dare still to
settle, they wait for that.
-}
times : RoomView -> Recap -> { landed : Int, walkUp : Int, end : Int }
times room recap =
    let
        landed =
            if recap.why == Started then
                0

            else
                openMs + (arrivals (scores room recap) |> List.maximum |> Maybe.map ((+) 500) |> Maybe.withDefault 0)

        next =
            if recap.why == Started then
                0

            else
                landed + landedMs
    in
    { landed = landed
    , walkUp = next
    , end =
        if nextUp room == Nothing then
            next

        else
            next + walkUpMs
    }


nextUp : RoomView -> Maybe RoomView.Person
nextUp room =
    case room.game of
        Just game ->
            if game.moment == RoomView.BetweenTurns && game.toJudge == Nothing then
                List.filter (\person -> Just person.id == game.suggested) room.people |> List.head

            else
                Nothing

        Nothing ->
            Nothing


momentAfter : Int -> RoomView -> Recap -> Moment
momentAfter passed room recap =
    let
        { landed, walkUp, end } =
            times room recap
    in
    if passed < landed then
        Racing (shownAt (passed - openMs) (scores room recap))

    else if passed < walkUp then
        Landed

    else if passed < end then
        WalkingUp

    else
        Done


{-| Only the latest, in case this screen was in the background for a while.
-}
sounds : { from : Int, before : Int, now : Int } -> RoomView -> Recap -> List Sound
sounds { from, before, now } room recap =
    let
        { landed, walkUp } =
            times room recap

        points =
            scores room recap

        race =
            if recap.why == Started then
                []

            else
                List.indexedMap (\i at -> ( openMs + at, Surge i )) (arrivals points)
                    ++ (if steps points == 0 then
                            []

                        else if leader points.now /= Nothing && leader points.now /= leader points.was then
                            [ ( landed, TakesTheLead ) ]

                        else
                            [ ( landed, Settles ) ]
                       )

        voice =
            case nextUp room of
                Just person ->
                    [ ( walkUp + 500, Voice person.emblem 0 ) ]

                Nothing ->
                    []
    in
    (race ++ voice)
        |> List.filter (\( when, _ ) -> before < from + when && from + when <= now)
        |> List.reverse
        |> List.take 1
        |> List.map Tuple.second
