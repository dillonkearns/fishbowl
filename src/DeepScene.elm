module DeepScene exposing (Cast, Picture(..), height, view)

{-| The sea in Deep Down, from the boats to the sand. It is drawn 402 wide and
752 high, and spills over its edges so that it fills any screen.

The teams' colors come from `--dive` and `--light` on whatever it is in.

-}

import Creature
import Dive
import Hats exposing (Look)
import Html exposing (Html)
import Html.Attributes
import Ink exposing (ink)
import Rides exposing (Ride)
import Svg exposing (Svg, g, path)
import Svg.Attributes as A
import Vessel


type alias Cast =
    { ride : Maybe Ride, hider : Maybe Look, diver : Maybe Look, bearer : Maybe Look }


{-| `drop` and `t` are how long that has been going, in milliseconds.
-}
type Picture
    = Hiding { at : Int, aim : Maybe Int }
    | Aiming { aim : Int, handle : Bool }
    | Lights { dive : Int, drop : Float, way : Maybe Bool }
    | Searching { dive : Int, at : Int, up : Bool, points : Int, bonus : Int, t : Float }


height : Float
height =
    752


{-| Everything the drawing needs to know about one moment.
-}
type alias Now =
    { night : Float
    , near : Float

    -- Where the points for a dive would be, in metres.
    , zone : Maybe Int
    , drop : Float
    , aim : Float
    , reach : Float
    , ghosts : Maybe (Maybe Bool)
    }


view : Cast -> Picture -> Html msg
view cast picture =
    let
        still =
            { night = 0, near = 0, zone = Nothing, drop = Dive.dropMs, aim = -90, reach = 0, ghosts = Nothing }

        now =
            case picture of
                Hiding { aim } ->
                    { still | night = 1, zone = aim }

                Aiming { aim } ->
                    { still | zone = Just aim, drop = 0 }

                Lights { dive, drop, way } ->
                    { still
                        | zone = Just dive
                        , drop = drop
                        , aim =
                            case way of
                                Just True ->
                                    0

                                Just False ->
                                    -180

                                Nothing ->
                                    -90
                        , ghosts =
                            if drop >= Dive.dropMs then
                                Just way

                            else
                                Nothing
                    }

                Searching search ->
                    searching search still

        level =
            case picture of
                Hiding { at, aim } ->
                    Maybe.withDefault at aim

                _ ->
                    Maybe.withDefault 40 now.zone

        y =
            place level

        reachDown =
            now.aim < -90

        -- The camera follows the light.
        zoom =
            1 + 0.7 * now.near

        focus =
            { x = 170
            , y =
                y
                    + now.near
                    * max 0 (now.reach - 110)
                    * (if reachDown then
                        1

                       else
                        -1
                      )
            }

        camera =
            "translate("
                ++ px (focus.x + (201 - focus.x) * now.near - zoom * focus.x)
                ++ ","
                ++ px (focus.y + (400 - focus.y) * now.near - zoom * focus.y)
                ++ ") scale("
                ++ String.fromFloat zoom
                ++ ")"
    in
    Svg.svg
        [ A.viewBox ("0 0 402 " ++ String.fromFloat height)
        , A.class "deep-sea"
        , Html.Attributes.attribute "aria-hidden" "true"
        ]
        [ g [ A.transform camera ]
            (List.concat
                [ water now.night
                , case now.zone of
                    Just _ ->
                        [ g [ moved 0 y ] (zones now) ]

                    Nothing ->
                        []
                , weeds now.night
                , gauge now level
                , [ g [ A.class "deep-scenery" ] (divers cast picture now y zoom) ]
                , sand now.night
                ]
            )
        ]


searching : { a | dive : Int, at : Int, up : Bool, t : Float } -> Now -> Now
searching { dive, at, up, t } still =
    let
        plan =
            Dive.search { dive = dive, at = at, up = up }

        looking =
            t > Dive.clickMs && t < plan.found && Maybe.withDefault (t + 1) plan.wait > t

        -- Nobody holds a flashlight perfectly still.
        wobble =
            if looking then
                5 * sin (t / 210) * min 1 ((t - Dive.clickMs) / 500) * min 1 ((plan.found - t) / 400)

            else
                0
    in
    { still
        | night = Dive.ease (t / 800) * (1 - Dive.ease ((t - plan.out) / 700))
        , near = Dive.ease (t / 1000) * (1 - Dive.ease ((t - plan.out) / 700))
        , zone = Just dive
        , reach =
            if t >= Dive.clickMs then
                Dive.track plan.reach t

            else
                0
        , aim = Dive.track plan.turn t + wobble
    }


place : Int -> Float
place metres =
    Dive.surface + Dive.metre * toFloat metres



-- THE SEA


{-| Day underneath and night on top, so that it can get dark gradually.
-}
dayAndNight : String -> Float -> (List (Svg.Attribute msg) -> Svg msg) -> List (Svg msg)
dayAndNight name night draw =
    -- The day would show through at the edges of the dark.
    [ draw
        [ A.class ("day-" ++ name)
        , A.opacity
            (if night >= 1 then
                "0"

             else
                "1"
            )
        ]
    , draw [ A.class ("night-" ++ name), A.opacity (String.fromFloat night) ]
    ]


water : Float -> List (Svg msg)
water night =
    dayAndNight "sky" night (\looks -> Svg.rect (looks ++ [ A.x "-3000", A.y "-3000", A.width "6000", A.height "6000" ]) [])
        ++ dayAndNight "sea" night (\looks -> path (A.d ("M-3000 222" ++ String.repeat 20 "c50-16 100-16 150 0s100 14 150 0" ++ "V3000H-3000z") :: looks) [])


sand : Float -> List (Svg msg)
sand night =
    dayAndNight "sand" night (\looks -> path (A.d ("M-3000 746" ++ String.repeat 15 "c66-11 133-11 200 0s133 8 200 0" ++ "V3000H-3000z") :: looks) [])


weeds : Float -> List (Svg msg)
weeds night =
    let
        weed x size =
            path [ A.d "M0 0c-12-40 12-52 2-88 20 24 8 52 20 88zM28 0c-6-26 10-36 6-58 14 18 6 38 14 58z", A.transform ("translate(" ++ px x ++ " 750) scale(" ++ String.fromFloat size ++ ")") ] []
    in
    [ g [ A.fill "#46b36b", A.opacity (String.fromFloat (1 - night)) ] (List.map2 weed [ 16, 60, -190, -420, -468 ] [ 0.9, 0.7, 0.8, 1, 0.7 ]) ]


zones : Now -> List (Svg msg)
zones now =
    let
        band strength top =
            Svg.rect [ A.class "dive-fill", A.x "-3000", A.width "6000", A.y (px -top), A.height (px (2 * top)), A.fillOpacity (String.fromFloat strength) ] []

        -- It dims with the lights, except for the middle.
        dim from to =
            from + (to - from) * now.night

        -- Out of the way of the numbers on the gauge, or beside the light.
        x =
            if now.near > 0.5 then
                76

            else
                320

        number ( value, y ) =
            label
                [ A.class
                    (if value == 4 then
                        "deep-worth best"

                     else
                        "deep-worth"
                    )
                , A.x (px x)
                , A.y (px y)
                ]
                (String.fromInt value)
    in
    -- Each one shows through the next, so these add up to what they look like.
    [ band (dim 0.32 0.26) 78, band (dim 0.47 0.32) 48, band (dim 1 0.8) 18 ]
        ++ [ g [ A.class (inkOrWhite now) ] (List.map number [ ( 2, -54 ), ( 3, -24.5 ), ( 4, 8.8 ), ( 3, 41.5 ), ( 2, 72 ) ]) ]


inkOrWhite : Now -> String
inkOrWhite now =
    if now.night > 0.5 then
        "deep-white"

    else
        "deep-ink"


gauge : Now -> Int -> List (Svg msg)
gauge now level =
    let
        mark metres =
            let
                big =
                    modBy 10 metres == 0

                long =
                    if big then
                        20

                    else
                        11
            in
            path
                [ A.d ("M402 " ++ px (place metres) ++ "h-" ++ px long)
                , A.strokeWidth
                    (if big then
                        "4"

                     else
                        "3"
                    )
                ]
                []

        number metres =
            label
                [ A.class "deep-metres"
                , A.x "376"
                , A.y (px (place metres + 6))

                -- Kept, so that nothing under a finger is taken away.
                , A.opacity
                    (if abs (metres - level) < 5 then
                        "0"

                     else
                        "1"
                    )
                ]
                (String.fromInt metres)
    in
    [ g [ A.class ("deep-gauge " ++ inkOrWhite now) ]
        (List.map (\i -> mark (5 * i)) (List.range 0 20) ++ List.map (\i -> number (10 * i)) (List.range 0 10))
    ]


label : List (Svg.Attribute msg) -> String -> Svg msg
label looks words =
    Svg.text_ looks [ Svg.text words ]



-- EVERYBODY IN IT


divers : Cast -> Picture -> Now -> Float -> Float -> List (Svg msg)
divers cast picture now y zoom =
    let
        crew =
            crewAt cast now y

        -- Where whoever is hiding is, once this phone may show it.
        hiderAt x level size =
            case cast.hider of
                Just look ->
                    [ Creature.placed { x = x, y = place level, size = size } look ]

                Nothing ->
                    []

        tag level =
            depthTag now level
    in
    case picture of
        Hiding { at, aim } ->
            case aim of
                Just target ->
                    hiderAt 122 at 102 ++ [ tag target ]

                Nothing ->
                    hiderAt 200 at 142 ++ [ tag at ]

        Aiming { aim, handle } ->
            crew.behind
                ++ crew.front
                ++ [ g
                        [ moved 250 y
                        , A.class "deep-handle"
                        , A.opacity
                            (if handle then
                                "1"

                             else
                                "0"
                            )
                        ]
                        [ Svg.circle [ A.r "25", A.fill "#ffffff", A.stroke ink, A.strokeWidth "5" ] []
                        , path [ A.d "M-8-6l8-8 8 8M-8 6l8 8 8-8", A.fill "none", A.stroke ink, A.strokeWidth "4.5", A.strokeLinecap "round", A.strokeLinejoin "round" ] []
                        ]
                   , tag aim
                   ]

        Lights { dive } ->
            (case now.ghosts of
                Just way ->
                    ghosts y way

                Nothing ->
                    []
            )
                ++ crew.behind
                ++ crew.front
                ++ [ tag dive ]

        Searching search ->
            let
                plan =
                    Dive.search { dive = search.dive, at = search.at, up = search.up }

                perfect =
                    plan.wait /= Nothing

                found =
                    search.t >= plan.found

                gap =
                    abs (toFloat (search.dive - search.at) * Dive.metre)

                hiderX =
                    if perfect then
                        lampX - 54

                    else
                        lampX

                hiderY =
                    place search.at

                size =
                    56 * (1 + 0.25 * (1 - now.near))

                aimed =
                    "translate(" ++ px lampX ++ " " ++ px y ++ ") rotate(" ++ px now.aim ++ ")"

                on =
                    now.reach > 1

                -- Just ahead of the light, and only when it is coming their way.
                eyes =
                    not found
                        && not perfect
                        && (Maybe.map (.again >> (>) search.t) plan.wrong |> Maybe.withDefault True)
                        && (now.reach > 4)
                        && (now.reach > gap - 150)
                        && (now.reach < gap - 24)

                above =
                    if perfect || search.dive > search.at then
                        -1

                    else
                        1

                below =
                    if perfect || search.at < search.dive then
                        1

                    else
                        -1
            in
            List.concat
                [ if on then
                    [ Svg.defs [] [ Svg.clipPath [ A.id "lit" ] [ path [ A.d (cone now.reach), A.transform aimed ] [] ] ]
                    , path [ A.d (cone now.reach), A.transform aimed, A.class "light-fill" ] []
                    ]

                  else
                    []
                , if found then
                    [ g [ A.id "found" ] (hiderAt hiderX search.at size) ]

                  else if on then
                    [ g [ A.clipPath "url(#lit)" ] (hiderAt hiderX search.at size) ]

                  else
                    []
                , if eyes then
                    [ g [ moved hiderX hiderY ]
                        [ g [ A.class "deep-eyes" ]
                            [ Svg.circle [ A.cx "-12", A.r "8", A.fill "#ffffff" ] []
                            , Svg.circle [ A.cx "12", A.r "8", A.fill "#ffffff" ] []
                            , Svg.circle [ A.cx "-11", A.cy "1", A.r "3.8", A.fill ink ] []
                            , Svg.circle [ A.cx "13", A.cy "1", A.r "3.8", A.fill ink ] []
                            ]
                        ]
                    ]

                  else
                    []
                , crew.behind
                , crew.front
                , [ tag search.dive ]
                , if found then
                    let
                        over =
                            hiderY + above * (size * 0.6 + 27 / zoom)

                        -- Up in the shallows the words are in the way once the
                        -- lights are back, so the points move over.
                        ( ( x, height_ ), lower ) =
                            if above > 0 || search.at > 32 then
                                ( ( if perfect then
                                        92

                                    else
                                        hiderX
                                  , over
                                  )
                                , 0
                                )

                            else if perfect then
                                ( ( mix 92 72, mix over (hiderY + 60) ), 1 - now.near )

                            else
                                ( ( mix hiderX (hiderX - 80), mix over (max hiderY (place 24)) ), 0 )

                        mix dark light =
                            dark + (light - dark) * (1 - now.near)
                    in
                    [ badge "dive-fill" zoom x height_ search.points
                    , badge "light-fill" zoom lampX (y + below * (66 + 42 * lower)) search.bonus
                    ]

                  else
                    []
                ]


{-| The other team's flashlight is held out here.
-}
lampX : Float
lampX =
    138


diverX : Float
diverX =
    250


type alias Crew msg =
    { behind : List (Svg msg), front : List (Svg msg) }


{-| The boat, and the two who go down from it. They start on board, hop over the
side one after the other, and sink to where the team chose.
-}
crewAt : Cast -> Now -> Float -> Crew msg
crewAt cast now y =
    let
        late =
            now.drop - 350

        hop t =
            Dive.ease (t / 500)

        sink t =
            Dive.ease ((t - 100) / 1250)

        arc t =
            if t > 0 && t < 500 then
                26 * sin (pi * t / 500)

            else
                0

        -- There's a lot of hull above the water on a submarine.
        deck =
            case cast.ride of
                Just Rides.Submarine ->
                    -28

                _ ->
                    0

        diver =
            { x = 212 + (diverX - 212) * hop now.drop, y = 178 + deck + (y - 178 - deck) * sink now.drop - arc now.drop }

        bearer =
            { x = 302 + (188 - 302) * hop late, y = 164 + deck + (y - 164 - deck) * sink late - arc late }

        aim =
            now.aim * pi / 180

        undecided =
            now.ghosts == Just Nothing || now.drop < Dive.dropMs

        hand =
            if undecided then
                { x = lampX + 21, y = bearer.y + 8 }

            else
                { x = lampX - 27 * sin aim, y = bearer.y + 27 * cos aim }

        armed =
            now.drop > 850

        aboard t =
            if t > 0 then
                []

            else
                [ A.clipPath "url(#deck)" ]

        ride =
            Maybe.map Vessel.floating cast.ride |> Maybe.withDefault { back = [], front = [] }

        boat =
            g [ A.transform "translate(156 113) scale(.49)" ]
    in
    { behind =
        List.concat
            [ [ Svg.defs [] [ Svg.clipPath [ A.id "deck" ] [ Svg.rect [ A.x "-400", A.y "-400", A.width "1400", A.height (px (400 + Dive.surface - 6)) ] [] ] ]
              , boat ride.back
              ]
            , if now.drop > 0 then
                let
                    line =
                        "M272 232C300 " ++ px (232 + 0.35 * (diver.y - Dive.surface)) ++ " 220 " ++ px (diver.y - 52 - 0.3 * (diver.y - Dive.surface)) ++ " " ++ px diver.x ++ " " ++ px (diver.y - 48)
                in
                [ g [ A.fill "none", A.strokeLinecap "round" ]
                    [ path [ A.d line, A.stroke ink, A.strokeWidth "11" ] []
                    , path [ A.d line, A.stroke "#f0c078", A.strokeWidth "5" ] []
                    ]
                ]

              else
                []
            , [ g (aboard now.drop)
                    [ g [ A.transform ("translate(" ++ px diver.x ++ " " ++ px diver.y ++ ") scale(" ++ String.fromFloat (0.72 + 0.14 * hop now.drop) ++ ")") ] (suit cast.diver) ]
              ]
            , [ g (aboard late)
                    ((if armed then
                        let
                            arm =
                                "M" ++ px (bearer.x - 8) ++ " " ++ px (bearer.y + 8) ++ "L" ++ px hand.x ++ " " ++ px hand.y
                        in
                        [ g [ A.fill "none", A.strokeLinecap "round" ]
                            [ path [ A.d arm, A.stroke ink, A.strokeWidth "20" ] []
                            , path [ A.d arm, A.stroke "#dcc9a0", A.strokeWidth "12" ] []
                            ]
                        , g [ A.transform ("translate(" ++ px lampX ++ " " ++ px bearer.y ++ ") rotate(" ++ px now.aim ++ ")") ]
                            (if undecided then
                                -- Seen from the front, until it is pointed somewhere.
                                [ Svg.circle [ A.r "21", A.fill "#ffffff", A.stroke ink, A.strokeWidth "4.5" ] []
                                , Svg.circle [ A.r "10", A.class "light-fill", A.stroke ink, A.strokeWidth "4" ] []
                                ]

                             else
                                [ path [ A.d "M-18 0h36l-10 13v27h-16V13z", A.fill ink, A.stroke ink, A.strokeWidth "7", A.strokeLinejoin "round" ] []
                                , path [ A.d "M-8 13h16v27h-16z", A.class "light-fill" ] []
                                , path [ A.d "M-18 0h36l-10 13h-16z", A.fill "#ffffff" ] []
                                ]
                            )
                        , Svg.circle [ A.cx (px hand.x), A.cy (px hand.y), A.r "8", A.fill "#dcc9a0", A.stroke ink, A.strokeWidth "4" ] []
                        ]

                      else
                        []
                     )
                        ++ (case cast.bearer of
                                Just look ->
                                    [ Creature.placed { x = bearer.x, y = bearer.y, size = 74 - 13 * hop late } look ]

                                Nothing ->
                                    []
                           )
                    )
              ]
            ]
    , front = [ boat ride.front ]
    }


{-| A big old copper diving suit, with the face at 0, 0.
-}
suit : Maybe Look -> List (Svg msg)
suit look =
    let
        parts =
            [ ( "#dcc9a0", "M-34 34h68l12 44q2 10-8 10h-76q-10 0-8-10z" )
            , ( "#dcc9a0", "M40 44c18 6 26 20 24 34l-16 2c-2-12-6-18-14-22z" )
            , ( "#5b7389", "M-36 84h28v18h-40q0-14 12-18zM36 84H8v18h40q0-14-12-18z" )
            , ( "#f0c078", "M-10-62h20v18h-20z" )
            , ( "#e0924f", "M0-50a48 48 0 0 1 48 48c0 18-8 32-18 40h-60c-10-8-18-22-18-40a48 48 0 0 1 48-48z" )
            , ( "#f0c078", "M-46 32h92q6 0 6 7t-6 8h-92q-6 0-6-8t6-7z" )
            ]
    in
    [ Svg.defs [] [ Svg.clipPath [ A.id "pane" ] [ Svg.circle [ A.r "26" ] [] ] ]
    , g [ A.fill ink, A.stroke ink, A.strokeWidth "8", A.strokeLinejoin "round" ] (List.map (\( _, d ) -> path [ A.d d ] []) parts)
    ]
        ++ List.map (\( color, d ) -> path [ A.d d, A.fill color ] []) parts
        ++ [ path [ A.d "M22-44a48 48 0 0 1 8 82h-16c18-20 22-54 8-82z", A.fill "#bd6d33" ] []
           , path [ A.d "M-24 66h48", A.stroke "#c0aa7c", A.strokeWidth "9" ] []
           , Svg.rect [ A.x "-9", A.y "59", A.width "18", A.height "14", A.rx "3", A.fill "#f0c078", A.stroke ink, A.strokeWidth "3.5" ] []
           , path [ A.d "M-30 39.5h.1M-10 39.5h.1M10 39.5h.1M30 39.5h.1", A.stroke ink, A.strokeWidth "6", A.strokeLinecap "round" ] []
           , Svg.circle [ A.r "35", A.fill "#f0c078", A.stroke ink, A.strokeWidth "4.5" ] []
           , Svg.circle [ A.r "27", A.fill "#eafafb" ] []
           , g [ A.clipPath "url(#pane)" ]
                (case look of
                    Just one ->
                        [ Creature.placed { x = 0, y = 0, size = 78 } one ]

                    Nothing ->
                        []
                )
           , Svg.circle [ A.r "27", A.fill "none", A.stroke ink, A.strokeWidth "4" ] []
           , path [ A.d "M-16-12c3-5 7-8 12-9", A.stroke "#ffffff", A.strokeWidth "5", A.strokeLinecap "round", A.fill "none" ] []
           ]



-- MARKS


{-| How far the light could go each way, and what that would win.
-}
ghosts : Float -> Maybe Bool -> List (Svg msg)
ghosts y way =
    let
        ghost isUp =
            let
                far =
                    if isUp && y > place 41 then
                        -- Short of the words at the top.
                        y - place 22

                    else if isUp then
                        y - Dive.surface - 14

                    else
                        Dive.floor - y - 4

                outline =
                    [ A.d (cone far)
                    , A.transform
                        ("translate("
                            ++ px lampX
                            ++ " "
                            ++ px y
                            ++ (if isUp then
                                    ")"

                                else
                                    ") scale(1 -1)"
                               )
                        )
                    ]

                middle =
                    max 40 (far * 0.55)
                        * (if isUp then
                            -1

                           else
                            1
                          )
            in
            if way == Just (not isUp) then
                []

            else
                [ path
                    (outline
                        ++ [ A.class "light-fill"
                           , A.fillOpacity
                                (if way == Just isUp then
                                    ".55"

                                 else
                                    "0"
                                )
                           ]
                    )
                    []
                , path (outline ++ [ A.fill "none", A.stroke ink, A.strokeWidth "4.5", A.strokeLinecap "round", A.strokeDasharray ".1 9.5" ]) []
                , g [ moved lampX (y + middle) ]
                    [ Svg.circle [ A.r "19", A.class "light-fill", A.stroke ink, A.strokeWidth "4.5" ] []
                    , label [ A.class "deep-worth deep-ink", A.y "8.5" ] "1"
                    ]
                ]
    in
    ghost True ++ ghost False


cone : Float -> String
cone far =
    let
        w =
            19 + 0.15 * far
    in
    "M-19 0H19L" ++ px w ++ " " ++ px -far ++ "H" ++ px -w ++ "Z"


depthTag : Now -> Int -> Svg msg
depthTag now level =
    g [ moved 336 (place level), A.id "depth-tag", A.class ("deep-tag " ++ inkOrWhite now) ]
        [ Svg.rect [ A.y "-16", A.width "62", A.height "32", A.rx "16" ] []
        , label [ A.x "31", A.y "6.5" ] (String.fromInt level ++ " m")
        ]


badge : String -> Float -> Float -> Float -> Int -> Svg msg
badge fill zoom x y points =
    g [ moved x y ]
        [ g [ A.transform ("scale(" ++ String.fromFloat (1 / zoom) ++ ")") ]
            [ g [ A.class "deep-badge" ]
                [ Svg.rect [ A.x "-54", A.y "-19", A.width "108", A.height "38", A.rx "19", A.class fill, A.stroke ink, A.strokeWidth "5" ] []
                , label [ A.y "7", A.class "deep-ink" ]
                    (String.fromInt points
                        ++ (if points == 1 then
                                " point"

                            else
                                " points"
                           )
                    )
                ]
            ]
        ]


moved : Float -> Float -> Svg.Attribute msg
moved x y =
    A.transform ("translate(" ++ px x ++ " " ++ px y ++ ")")


px : Float -> String
px value =
    String.fromFloat (toFloat (round (value * 100)) / 100)
