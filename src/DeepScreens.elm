module DeepScreens exposing (hidingScreen, hostGame, hostNow, screen)

{-| The screens for Deep Down. Everybody looks at the same sea, and each team's
phones have that team's job on them when it is their turn.
-}

import Creature
import Deep
import DeepScene exposing (Picture(..))
import DeepView exposing (DeepView, Moment(..), Secret)
import Dive
import Finale
import Game exposing (Action(..), TeamId)
import Html exposing (Html, button, div, h1, h2, p, span, text)
import Html.Attributes as Attr exposing (class, classList, disabled, id)
import Html.Events as Events exposing (onClick)
import Icon
import Json.Decode as Decode
import Race
import RoomView exposing (Person, RoomView)
import TeamColor
import Turns
import Types exposing (..)
import Ui


do : Deep.Action -> FrontendMsg
do =
    InDeep >> Did


hiderName : RoomView -> DeepView -> String
hiderName room deep =
    Ui.findPerson room deep.hider |> Maybe.map .name |> Maybe.withDefault "Somebody"


{-| Screens that belong to the phone somebody is hiding on, even if nobody has
joined on it.
-}
hidingScreen : RoomView -> DeepView -> Maybe (Html FrontendMsg)
hidingScreen room deep =
    case ( deep.secret, deep.moment ) of
        ( Just secret, NextUp ) ->
            Just (spotScreen room deep secret)

        ( Just secret, Choosing { aim } ) ->
            Just (straightFace room deep secret aim (Ui.teamName room deep.team ++ " is choosing where to dive. Don't give anything away."))

        ( Just secret, Lighting { dive } ) ->
            Just (straightFace room deep secret dive (Ui.teamName room deep.light ++ " is picking up or down. Don't give anything away."))

        _ ->
            Nothing


screen : FrontendModel -> RoomView -> DeepView -> Html FrontendMsg
screen model room deep =
    case deep.moment of
        NextUp ->
            nextUpScreen room deep

        Choosing { aim } ->
            choosingScreen model room deep (Maybe.map .to model.aiming |> Maybe.withDefault aim)

        Lighting { dive } ->
            lightingScreen model room deep dive

        Revealed ->
            revealScreen model room deep

        GameOver ->
            overScreen model room deep



-- WHO HIDES NEXT


{-| Whoever is on the team that's up, apart from the hider.
-}
divingFor : RoomView -> DeepView -> List Person
divingFor room deep =
    List.filter (\one -> one.team == deep.team && Just one.id /= deep.hider) room.people


nextUpScreen : RoomView -> DeepView -> Html FrontendMsg
nextUpScreen room deep =
    let
        person =
            Ui.findPerson room deep.hider

        name =
            hiderName room deep

        diving =
            divingFor room deep |> List.map .name
    in
    div [ class "between turns deep-next" ]
        [ div [ class ("up-next " ++ Ui.teamClass room deep.team), id "up-next" ]
            [ if deep.clue == 1 then
                div [ class "up-round" ] [ h2 [] [ text "Hide, then give one clue out loud" ] ]

              else
                text ""
            , Turns.roster room { label = "Who's hiding", pick = Deep.PickHider >> InDeep, open = not deep.claimed } deep.team person
            , h1 [ class ("up-name " ++ Turns.nameSize name), id "up-name" ]
                [ text
                    (name
                        ++ (if deep.claimed then
                                " is hiding"

                            else if deep.clue == 1 then
                                " hides first"

                            else
                                " hides next"
                           )
                    )
                ]
            , p [ class "up-team" ]
                [ text
                    ((case diving of
                        [] ->
                            "Anybody can dive. "

                        [ one ] ->
                            one ++ " dives. "

                        _ ->
                            Ui.listNames diving ++ " dive. "
                     )
                        ++ Ui.teamName room deep.light
                        ++ " has the flashlight."
                    )
                ]
            , if deep.claimed then
                p [ class "up-team" ] [ text "Listen for the clue." ]

              else
                startHiding room person
            ]
        , div [ class "between-side" ] [ race Nothing room deep ]
        ]


{-| On the phone of whoever is hiding, when it is only theirs. Any other phone
still can, in case theirs is out of reach.
-}
startHiding : RoomView -> Maybe Person -> Html FrontendMsg
startHiding room person =
    let
        name =
            Maybe.map .name person |> Maybe.withDefault "hiding"

        here =
            List.any (\mine -> Just mine.id == Maybe.map .id person) room.mine
    in
    if here || Maybe.map .here person /= Just True then
        button [ class "primary go", id "claim-hiding", onClick (do Deep.ClaimHiding) ]
            [ span [] [ text ("I'm " ++ name) ]
            , span [ class "under" ] [ text "Don't let anybody see the screen" ]
            ]

    else
        div [ class "start-where" ]
            [ p [ id "start-where" ] [ text (name ++ ", hide on your phone") ]
            , button [ class "quiet", id "claim-hiding", onClick (do Deep.ClaimHiding) ] [ text "Or hide here" ]
            ]


race : Maybe Int -> RoomView -> DeepView -> Html msg
race counted room deep =
    let
        isOver =
            deep.moment == GameOver

        notes score =
            List.filterMap identity
                [ Just ("Diving: " ++ String.fromInt score.dives)
                , Just ("Flashlight: " ++ String.fromInt score.lights)
                , if score.fixes == 0 then
                    Nothing

                  else
                    Just ("Fixes: " ++ String.fromInt score.fixes)
                ]
    in
    Turns.race
        { counted = counted
        , isOver = isOver

        -- A fair share of these is what it takes to win.
        , along = Race.along { points = deep.firstTo * List.length deep.scores, teams = List.length deep.scores }
        , headline =
            if isOver then
                Nothing

            else
                Just
                    (div [ class "deep-standing" ]
                        [ h2 [ class "headline", id "standing" ] [ text (standing room deep) ]
                        , p [] [ text ("First to " ++ String.fromInt deep.firstTo ++ " wins.") ]
                        ]
                    )
        }
        room
        (List.map (\score -> { team = score.team, total = score.total, gained = score.gained, notes = notes score }) deep.scores)


standing : RoomView -> DeepView -> String
standing room deep =
    let
        ranked =
            List.sortBy (\score -> -score.total) deep.scores

        name score =
            Ui.teamName room score.team
    in
    case ranked of
        first :: second :: _ ->
            if List.all (\score -> score.total == 0) ranked then
                "Nobody's moved yet"

            else if first.total == second.total then
                "It's level at the front"

            else if first.total >= deep.firstTo - 2 then
                name first ++ " only needs " ++ String.fromInt (max 1 (deep.firstTo - first.total)) ++ " more"

            else if List.length ranked == 2 then
                name second ++ " is " ++ String.fromInt (first.total - second.total) ++ " behind"

            else
                name first ++ " is " ++ String.fromInt (first.total - second.total) ++ " ahead"

        _ ->
            ""



-- THE SEA


type alias Sea =
    { look : String
    , sky : String
    , head : String
    , sub : String
    , picture : Picture
    , steer : List (Html.Attribute FrontendMsg)
    , words : Maybe { top : String, bottom : String }
    , asides : List (Html FrontendMsg)
    , actions : List (Html FrontendMsg)
    }


sea : RoomView -> DeepView -> Sea -> Html FrontendMsg
sea room deep { look, sky, head, sub, picture, steer, words, asides, actions } =
    let
        lookOf player =
            Ui.findPerson room player |> Maybe.map Ui.look

        paint team =
            List.filter (\boat -> boat.team == team) room.fleet
                |> List.head
                |> Maybe.map (.color >> TeamColor.paint)
                |> Maybe.withDefault "var(--sun)"

        -- Long ones step down so that they always fit.
        size =
            case words of
                Just { top, bottom } ->
                    if String.length top > 10 || String.length bottom > 14 then
                        "deep-long"

                    else
                        "deep-short"

                Nothing ->
                    "deep-short"

        colors =
            "--dive: " ++ paint deep.team ++ "; --light: " ++ paint deep.light ++ "; --sky: " ++ sky
    in
    div [ class ("deep " ++ look ++ " " ++ size), Attr.attribute "style" colors ]
        [ div (class "deep-world" :: id "depth" :: steer)
            [ DeepScene.view
                { ride = List.filter (\boat -> boat.team == deep.team) room.fleet |> List.head |> Maybe.andThen .ride
                , hider = lookOf deep.hider
                , diver = lookOf deep.diver
                , bearer = lookOf deep.bearer
                }
                picture
            ]
        , div [ class "deep-words" ]
            [ div [ class "deep-head", Attr.attribute "aria-live" "polite" ]
                [ h1 [ id "deep-head" ] (String.lines head |> List.map (\line -> span [] [ text line ]))
                , if sub == "" then
                    text ""

                  else
                    p [ id "deep-sub" ] [ text sub ]
                ]
            , case words of
                Just { top } ->
                    p [ class "deep-top" ] [ text top ]

                Nothing ->
                    text ""
            ]
        , div [ class "deep-asides" ] asides
        , div [ class "deep-floor" ]
            [ p [ class "deep-bottom" ] [ text (Maybe.map .bottom words |> Maybe.withDefault "") ]
            , div [ class "deep-go" ] actions
            ]
        ]



-- HIDING


spotScreen : RoomView -> DeepView -> Secret -> Html FrontendMsg
spotScreen room deep secret =
    sea room
        deep
        { look = "deep-night"
        , sky = "#0b2545"
        , head = "You're hiding here"
        , sub = "Out loud, say one thing that belongs at this depth. No numbers!"
        , picture = Hiding { at = secret.at, aim = Nothing }
        , steer = []
        , words = Just secret.pair
        , asides =
            [ button [ class "quiet", id "other-words", onClick (do Deep.OtherWords) ] [ text "Different words" ]
            , button [ class "quiet", id "release-hiding", onClick (do Deep.ReleaseHiding) ] [ text "Not this phone" ]
            ]
        , actions = [ button [ class "primary", id "said-it", onClick (do Deep.SaidIt) ] [ text "I've said it" ] ]
        }


straightFace : RoomView -> DeepView -> Secret -> Int -> String -> Html FrontendMsg
straightFace room deep secret aim sub =
    sea room
        deep
        { look = "deep-night"
        , sky = "#0b2545"
        , head = "Keep a straight face"
        , sub = sub
        , picture = Hiding { at = secret.at, aim = Just aim }
        , steer = []
        , words = Just secret.pair
        , asides = []
        , actions =
            [ p [ class "deep-note" ] [ text "Only this phone can see you" ]
            , if room.isHost || List.any (\mine -> Just mine.id /= deep.hider) room.mine then
                button [ class "quiet", id "put-away", onClick (do Deep.PutAway) ] [ text "Pass it on" ]

              else
                text ""
            ]
        }



-- CHOOSING A DEPTH


choosingScreen : FrontendModel -> RoomView -> DeepView -> Int -> Html FrontendMsg
choosingScreen model room deep aim =
    sea room
        deep
        { look = "deep-day"
        , sky = "var(--dive)"
        , head = "Where is " ++ hiderName room deep ++ " hiding?"
        , sub =
            if deep.mayDive && List.isEmpty (divingFor room deep) then
                "Nobody is left to dive for " ++ Ui.teamName room deep.team ++ ", so anybody can dive."

            else if deep.mayDive then
                "How deep is that clue? Drag to choose."

            else
                Ui.teamName room deep.team
                    ++ " is choosing a depth."
                    ++ (if deep.mayPoint then
                            " You're up next."

                        else
                            ""
                       )
        , picture = Aiming { aim = aim, handle = deep.mayDive }
        , steer =
            if deep.mayDive then
                steering (Maybe.map .held model.aiming == Just True) aim

            else
                []
        , words = deep.pair
        , asides = []
        , actions =
            if deep.mayDive then
                [ button [ class "primary on-sand", id "dive", onClick (do (Deep.Dive aim)) ] [ text "Dive here" ] ]

            else
                []
        }


{-| The whole sea is the handle, so a thumb can be anywhere.
-}
steering : Bool -> Int -> List (Html.Attribute FrontendMsg)
steering held aim =
    let
        -- How far down a finger is, in metres.
        spot msg =
            Decode.map4
                (\y { top, scale } tall time ->
                    msg
                        { to = clamp Deep.shallowest Deep.deepest (round (((y - top) / scale / max 1 tall * DeepScene.height - Dive.surface) / Dive.metre))
                        , at = time
                        }
                )
                (Decode.field "pageY" Decode.float)
                (Decode.field "currentTarget" place)
                (Decode.at [ "currentTarget", "clientHeight" ] Decode.float)
                (Decode.field "timeStamp" Decode.float)

        key pressed =
            case pressed of
                "ArrowUp" ->
                    Decode.succeed (aim - 1)

                "ArrowDown" ->
                    Decode.succeed (aim + 1)

                "PageUp" ->
                    Decode.succeed (aim - 5)

                "PageDown" ->
                    Decode.succeed (aim + 5)

                _ ->
                    Decode.fail "Not for this"
    in
    [ class "deep-steer"
    , Attr.tabindex 0
    , Attr.attribute "role" "slider"
    , Attr.attribute "aria-label" "How deep to dive, in metres"
    , Attr.attribute "aria-orientation" "vertical"
    , Attr.attribute "aria-valuemin" (String.fromInt Deep.shallowest)
    , Attr.attribute "aria-valuemax" (String.fromInt Deep.deepest)
    , Attr.attribute "aria-valuenow" (String.fromInt aim)
    , Attr.attribute "aria-valuetext" (String.fromInt aim ++ " metres")
    , Events.on "pointerdown" (spot GrabbedDepth)
    , Events.preventDefaultOn "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen key
            |> Decode.map (\to -> ( NudgedDepth (clamp Deep.shallowest Deep.deepest to), True ))
        )
    ]
        ++ (if held then
                [ Events.on "pointermove" (spot DraggedDepth)
                , Events.on "pointerup" (Decode.succeed LetGoOfDepth)
                , Events.on "pointercancel" (Decode.succeed LetGoOfDepth)
                , Events.on "pointerleave" (Decode.succeed LetGoOfDepth)
                ]

            else
                []
           )


{-| How far down the page something is, and how big it is drawn. Phones on a page
at /moments are drawn smaller, and say so in `data-scale`.
-}
place : Decode.Decoder { top : Float, scale : Float }
place =
    let
        parent =
            Decode.oneOf
                [ Decode.field "offsetParent" (Decode.nullable (Decode.lazy (\_ -> place)))
                , Decode.succeed Nothing
                ]

        own =
            Decode.oneOf
                [ Decode.at [ "dataset", "scale" ] Decode.string
                    |> Decode.map (String.toFloat >> Maybe.withDefault 1)
                , Decode.succeed 1
                ]
    in
    Decode.map3
        (\outer top scale ->
            case outer of
                Just around ->
                    { top = around.top + around.scale * top, scale = around.scale * scale }

                Nothing ->
                    { top = top, scale = scale }
        )
        parent
        (Decode.field "offsetTop" Decode.float)
        own



-- POINTING THE FLASHLIGHT


lightingScreen : FrontendModel -> RoomView -> DeepView -> Int -> Html FrontendMsg
lightingScreen model room deep dive =
    let
        drop =
            passed model |> Maybe.withDefault Dive.dropMs

        landed =
            drop >= Dive.dropMs

        way =
            if deep.mayPoint then
                model.way

            else
                Nothing

        direction key icon label up =
            button
                [ classList [ ( "deep-way", True ), ( "chosen", way == Just up ) ]
                , id key
                , onClick (PointedFlashlight up)
                , Ui.pressed (way == Just up)
                ]
                [ icon, text label ]
    in
    sea room
        deep
        { look = "deep-day"
        , sky = "var(--light)"
        , head =
            if not landed then
                "Down they go"

            else if deep.mayDive && not deep.mayPoint then
                "You're at " ++ String.fromInt dive ++ " m"

            else
                "Which way is " ++ hiderName room deep ++ "?"
        , sub =
            if not landed then
                ""

            else if deep.mayPoint then
                "The right way wins 1 point."

            else
                Ui.teamName room deep.light ++ " picks up or down."
        , picture = Lights { dive = dive, drop = drop, way = way }
        , steer = []
        , words = deep.pair
        , asides = []
        , actions =
            if deep.mayPoint && landed then
                [ div [ class "deep-ways", Attr.attribute "role" "group", Attr.attribute "aria-label" "Which way to point the flashlight" ]
                    [ direction "way-up" Icon.up "Up" True, direction "way-down" Icon.down "Down" False ]
                , button
                    [ class "primary on-sand"
                    , id "shine"
                    , disabled (way == Nothing)
                    , onClick (do (Deep.Shine (Maybe.withDefault True way)))
                    ]
                    [ text "Shine it" ]
                ]

            else
                []
        }


{-| How long the dive or the search has been going on this phone, if it still is.
-}
passed : FrontendModel -> Maybe Float
passed model =
    Maybe.map (\from -> toFloat (model.now - from)) model.diveFrom



-- FINDING THEM


revealScreen : FrontendModel -> RoomView -> DeepView -> Html FrontendMsg
revealScreen model room deep =
    case deep.last of
        Nothing ->
            text ""

        Just last ->
            let
                plan =
                    Dive.search { dive = last.dive, at = last.at, up = last.up }

                t =
                    passed model |> Maybe.withDefault plan.end

                done =
                    t >= plan.out

                name =
                    hiderName room deep

                there up =
                    if up then
                        "Up there?"

                    else
                        "Down there?"

                headline =
                    if done then
                        Ui.teamName room last.team ++ " gets " ++ String.fromInt last.points ++ "\n" ++ Ui.teamName room last.light ++ " gets " ++ String.fromInt last.bonus

                    else if t >= plan.found then
                        "There's " ++ name ++ "!"

                    else if t < Dive.clickMs then
                        "Lights out…"

                    else if Maybe.map ((>) t) plan.wait == Just True then
                        "Wait…"

                    else if Maybe.map (.nope >> (>) t) plan.wrong == Just True then
                        "Nope. " ++ there (not last.up)

                    else
                        there last.up

                totals =
                    List.map (\score -> Ui.teamName room score.team ++ " has " ++ String.fromInt score.total) deep.scores |> String.join ", "

                over =
                    Deep.wins deep.firstTo (List.map .total deep.scores)
            in
            sea room
                deep
                { look =
                    if done then
                        "deep-day deep-result"

                    else
                        "deep-search"
                , sky = "#eafafb"
                , head = headline
                , sub =
                    if done then
                        name ++ " was at " ++ String.fromInt last.at ++ " m. " ++ totals ++ "."

                    else
                        ""
                , picture = Searching { dive = last.dive, at = last.at, up = last.up, points = last.points, bonus = last.bonus, t = t }
                , steer = []
                , words = deep.pair
                , asides = []
                , actions =
                    if done && not (List.isEmpty room.mine && not room.isHost) then
                        [ button [ class "primary on-sand", id "next-clue", onClick (do Deep.NextClue) ]
                            [ text
                                (if over then
                                    "See who won"

                                 else
                                    "Next clue"
                                )
                            ]
                        ]

                    else
                        []
                }


overScreen : FrontendModel -> RoomView -> DeepView -> Html FrontendMsg
overScreen model room deep =
    let
        best =
            List.map .total deep.scores |> List.maximum |> Maybe.withDefault 0

        winners =
            List.filter (\score -> score.total == best) deep.scores

        ( title, tint ) =
            case winners of
                [ winner ] ->
                    ( Ui.teamName room winner.team ++ " wins", Ui.teamClass room winner.team )

                _ ->
                    ( "It's a tie", "team-none" )
    in
    Finale.screen model
        room
        { best = best
        , title = title
        , tint = tint
        , creatures =
            List.filter (\person -> List.any (\winner -> winner.team == person.team) winners) room.people
                |> List.map Ui.look
                |> List.take 5
        , next =
            if room.isHost then
                button [ class "primary", id "play-again", onClick (Did PlayAgain) ] [ text "Play Deep Down again" ]
                    :: Ui.switchButtons room

            else
                []
        , story = text ""
        , scores = \counted -> race counted room deep
        }



-- HOST CONTROLS


hostNow : FrontendModel -> RoomView -> DeepView -> Html FrontendMsg
hostNow model room deep =
    let
        skip =
            button [ class "secondary", id "skip-clue", onClick (do Deep.SkipClue) ] [ text "Skip this clue" ]
    in
    div [ class "host-body" ]
        [ case deep.moment of
            Choosing { aim } ->
                let
                    depth =
                        Maybe.map .to model.aiming |> Maybe.withDefault aim

                    change to =
                        onClick (NudgedDepth (clamp Deep.shallowest Deep.deepest to))
                in
                div [ class "host-group" ]
                    [ h2 [] [ text (Ui.teamName room deep.team ++ " is choosing a depth") ]
                    , div [ class "stepper wide" ]
                        [ button [ class "round", id "shallower", change (depth - 1), Attr.attribute "aria-label" "Shallower" ] [ Icon.minus ]
                        , div [ class "stepper-words" ] [ span [ class "stepper-value" ] [ text (String.fromInt depth) ], span [] [ text "metres down" ] ]
                        , button [ class "round", id "deeper", change (depth + 1), Attr.attribute "aria-label" "Deeper" ] [ Icon.plus ]
                        ]
                    , button [ class "secondary", id "host-dive", onClick (do (Deep.Dive depth)) ] [ text "Dive for them" ]
                    , skip
                    ]

            Lighting _ ->
                div [ class "host-group" ]
                    [ h2 [] [ text (Ui.teamName room deep.light ++ " has the flashlight") ]
                    , div [ class "host-pair" ]
                        [ button [ class "secondary", id "host-shine-up", onClick (do (Deep.Shine True)) ] [ Icon.up, text "Up" ]
                        , button [ class "secondary", id "host-shine-down", onClick (do (Deep.Shine False)) ] [ Icon.down, text "Down" ]
                        ]
                    , button [ class "secondary", id "dive-again", onClick (do Deep.DiveAgain) ] [ text ("Let " ++ Ui.teamName room deep.team ++ " dive again") ]
                    , skip
                    ]

            Revealed ->
                button [ class "secondary", id "host-next-clue", onClick (do Deep.NextClue) ] [ text "Go to the next clue" ]

            NextUp ->
                div [ class "host-group" ]
                    [ if deep.secret == Nothing then
                        button [ class "secondary", id "hide-here", onClick (do Deep.ClaimHiding) ] [ text ("Hide " ++ hiderName room deep ++ " on this phone") ]

                      else
                        text ""
                    , skip
                    ]

            GameOver ->
                text ""
        , if deep.moment == GameOver then
            text ""

          else
            div [ class "host-group" ]
                [ h2 [] [ text "Who's hiding" ]
                , div [ class "chips" ]
                    (List.map
                        (\person ->
                            button
                                [ classList [ ( "chip", True ), ( Ui.teamClass room person.team, True ), ( "chosen", Just person.id == deep.hider ) ]
                                , id ("hide-" ++ String.fromInt person.id)
                                , onClick (do (Deep.SetHider person.id))
                                , Ui.pressed (Just person.id == deep.hider)
                                ]
                                [ Creature.wearing person, text person.name ]
                        )
                        room.people
                    )
                , p [] [ text "Tapping somebody means new words and a new spot." ]
                ]
        , div [ class "host-group" ]
            (h2 [] [ text "Points" ] :: List.map (pointsRow room) deep.scores)
        , undoButton "undo" deep
        ]


pointsRow : RoomView -> { score | team : TeamId, total : Int } -> Html FrontendMsg
pointsRow room { team, total } =
    let
        key =
            String.fromInt team

        name =
            Ui.teamName room team
    in
    div [ class ("points " ++ Ui.teamClass room team) ]
        [ span [] [ text name ]
        , button [ class "round", id ("points-minus-" ++ key), onClick (do (Deep.AdjustPoints team -1)), Attr.attribute "aria-label" ("Take a point from " ++ name) ] [ Icon.minus ]
        , span [ class "points-total" ] [ text (String.fromInt total) ]
        , button [ class "round", id ("points-plus-" ++ key), onClick (do (Deep.AdjustPoints team 1)), Attr.attribute "aria-label" ("Give a point to " ++ name) ] [ Icon.plus ]
        ]


undoButton : String -> DeepView -> Html FrontendMsg
undoButton key deep =
    button [ class "secondary", id key, disabled (not deep.canUndo), onClick (Did Undo) ] [ Icon.back, text "Undo the last thing" ]


hostGame : RoomView -> DeepView -> Html FrontendMsg
hostGame room deep =
    div [ class "host-group" ]
        [ h2 [] [ text ("Deep Down, clue " ++ String.fromInt deep.clue) ]
        , if deep.moment == GameOver then
            p [] [ text "The game is over. Undo brings it back." ]

          else
            div [ class "host-group" ]
                [ Ui.stepper "first-to" "Points to win" room.firstTo ( 4, 30 ) SetFirstTo
                , button [ class "secondary", id "host-finish", onClick (do Deep.Finish) ] [ text "Finish the game now" ]
                ]
        , undoButton "undo-game" deep
        ]
