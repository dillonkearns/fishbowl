module Ink exposing (Part, ball, body, dot, draw, eye, fitted, flipped, form, ink, limb, line, mirrored, moving, oval, scaled, shape, spikes, together, turned)

{-| Drawing with a bold outline, like a sticker.

Every part is kept twice: as a fat navy shape, and as the coloured drawing.
`draw` puts all the navy shapes behind all the coloured ones, so a whole
character gets one outline however many parts it has. A part that moves takes
its piece of the outline along.

-}

import Svg exposing (Svg)
import Svg.Attributes as A


type alias Part msg =
    { behind : List (Svg msg)
    , front : List (Svg msg)
    }


draw : List (Part msg) -> List (Svg msg)
draw parts =
    [ Svg.g [] (List.concatMap .behind parts)
    , Svg.g [] (List.concatMap .front parts)
    ]


ink : String
ink =
    "#0b2545"



-- FILLED PARTS


type Edge
    = Plain
    | Inked


{-| A detail that sits on something bigger, so it has no line of its own.
-}
shape : String -> String -> Part msg
shape color d =
    filled Plain Svg.path color [ A.d d ]


{-| A main part, with an ink line around it.
-}
form : String -> String -> Part msg
form color d =
    filled Inked Svg.path color [ A.d d ]


{-| A main part with a soft shadow down its right side. The second path is the
shadow: the part of the shape left over when it is moved up and to the left.
(Clipping it here instead would need ids, and the same creature is often on
screen more than once.)
-}
body : String -> String -> String -> Part msg
body color d shadow =
    let
        part =
            form color d
    in
    { part | front = part.front ++ [ Svg.path [ A.fill ink, A.fillOpacity "0.17", A.fillRule "evenodd", A.d shadow ] [] ] }


dot : String -> Float -> Float -> Float -> Part msg
dot color x y r =
    filled Plain Svg.circle color (circle x y r)


{-| A dot with an ink line around it.
-}
ball : String -> Float -> Float -> Float -> Part msg
ball color x y r =
    filled Inked Svg.circle color (circle x y r)


oval : String -> Float -> Float -> Float -> Float -> Float -> Part msg
oval color x y rx ry angle =
    filled Plain
        Svg.ellipse
        color
        [ A.cx (String.fromFloat x)
        , A.cy (String.fromFloat y)
        , A.rx (String.fromFloat rx)
        , A.ry (String.fromFloat ry)
        , A.transform (rotation angle x y)
        ]


{-| A ring of spikes around a point, reaching from one radius to another.
-}
spikes : String -> { x : Float, y : Float, from : Float, to : Float, count : Int, width : Float, start : Float } -> Part msg
spikes color ring =
    let
        point r angle =
            pair (ring.x + r * cos angle) (ring.y + r * sin angle)

        spike i =
            let
                angle =
                    ring.start + toFloat i * 2 * pi / toFloat ring.count
            in
            "M" ++ point ring.from (angle - ring.width) ++ "L" ++ point ring.to angle ++ "L" ++ point ring.from (angle + ring.width) ++ "z"
    in
    form color (String.concat (List.map spike (List.range 0 (ring.count - 1))))


filled : Edge -> (List (Svg.Attribute msg) -> List (Svg msg) -> Svg msg) -> String -> List (Svg.Attribute msg) -> Part msg
filled edge node color geometry =
    { behind = [ node (A.fill ink :: outline 8 ++ geometry) [] ]
    , front =
        [ node
            (A.fill color
                :: (case edge of
                        Plain ->
                            []

                        Inked ->
                            outline 2.8
                   )
                ++ geometry
            )
            []
        ]
    }


outline : Float -> List (Svg.Attribute msg)
outline width =
    [ A.stroke ink, A.strokeWidth (String.fromFloat width), A.strokeLinejoin "round" ]


circle : Float -> Float -> Float -> List (Svg.Attribute msg)
circle x y r =
    [ A.cx (String.fromFloat x), A.cy (String.fromFloat y), A.r (String.fromFloat r) ]



-- LINES


{-| A plain line, for mouths, brows and markings.
-}
line : String -> Float -> String -> Part msg
line color width d =
    { behind = [ stroke ink (width + 8) d ]
    , front = [ stroke color width d ]
    }


{-| A thick line with ink on both sides, for arms, tentacles and handles.
-}
limb : String -> Float -> String -> Part msg
limb color width d =
    { behind = [ stroke ink (width + 8) d ]
    , front = [ stroke ink (width + 2.8) d, stroke color (width - 1.4) d ]
    }


stroke : String -> Float -> String -> Svg msg
stroke color width d =
    Svg.path
        [ A.fill "none"
        , A.stroke color
        , A.strokeWidth (String.fromFloat width)
        , A.strokeLinecap "round"
        , A.strokeLinejoin "round"
        , A.d d
        ]
        []



-- EYES


{-| An eye, and how its owner feels about you. `top` and `low` say how far each
lid closes, from 0 to 1, and `look` is where the pupil has wandered to.
-}
eye : { x : Float, y : Float, size : Float, lid : String, top : Float, low : Float, tilt : Float, look : ( Float, Float ), pupil : Float } -> Part msg
eye e =
    let
        ( lookX, lookY ) =
            e.look

        plain color x y r =
            Svg.circle (A.fill color :: circle x y r) []

        lid amount angle lash =
            let
                r =
                    e.size + 0.9

                height =
                    r * (2 * amount - 1)

                half =
                    sqrt (r * r - height * height)

                large =
                    if height > 0 then
                        "1"

                    else
                        "0"
            in
            Svg.g [ A.transform ("translate(" ++ pair e.x e.y ++ ") rotate(" ++ String.fromFloat angle ++ ")") ]
                [ Svg.path [ A.fill e.lid, A.d ("M" ++ pair -half height ++ "A" ++ pair r r ++ " 0 " ++ large ++ " 1 " ++ pair half height ++ "z") ] []
                , if lash then
                    stroke ink 2.6 ("M" ++ pair (-half - 1.6) height ++ "H" ++ String.fromFloat (half + 1.6))

                  else
                    Svg.text ""
                ]
    in
    { behind = [ plain ink e.x e.y e.size ]
    , front =
        [ plain "#ffffff" e.x e.y e.size
        , plain ink (e.x + lookX) (e.y + lookY) (e.size * e.pupil)
        , plain "#ffffff" (e.x + lookX + e.size * 0.17) (e.y + lookY - e.size * 0.12) (e.size * 0.13)
        , if e.low > 0 then
            lid e.low (180 + e.tilt * 0.4) False

          else
            Svg.text ""
        , if e.top > 0 then
            lid e.top e.tilt True

          else
            Svg.text ""
        , Svg.g [ A.class "blink" ]
            [ plain e.lid e.x e.y (e.size + 0.9)
            , stroke ink 2.8 ("M" ++ pair (e.x - e.size * 0.8) (e.y + 1) ++ "q" ++ pair (e.size * 0.8) (e.size * 0.55) ++ " " ++ pair (e.size * 1.6) 0)
            ]
        ]
    }



-- GROUPS


together : List (Part msg) -> Part msg
together =
    grouped []


{-| Moved over by x and y, then made bigger or smaller.
-}
scaled : Float -> Float -> Float -> List (Part msg) -> Part msg
scaled x y size =
    grouped [ A.transform ("translate(" ++ pair x y ++ ") scale(" ++ String.fromFloat size ++ ")") ]


{-| Turned and resized so that one point of the drawing lands on another.
-}
fitted : { from : ( Float, Float ), to : ( Float, Float ), size : Float, angle : Float } -> List (Part msg) -> Part msg
fitted { from, to, size, angle } =
    grouped
        [ A.transform
            ("translate("
                ++ pair (Tuple.first to) (Tuple.second to)
                ++ ") rotate("
                ++ String.fromFloat angle
                ++ ") scale("
                ++ String.fromFloat size
                ++ ") translate("
                ++ pair -(Tuple.first from) -(Tuple.second from)
                ++ ")"
            )
        ]


turned : Float -> Float -> Float -> List (Part msg) -> Part msg
turned angle x y =
    grouped [ A.transform (rotation angle x y) ]


{-| On the other side instead.
-}
flipped : List (Part msg) -> Part msg
flipped =
    grouped [ A.transform "translate(120 0) scale(-1 1)" ]


{-| On both sides.
-}
mirrored : List (Part msg) -> Part msg
mirrored parts =
    grouped [] (parts ++ [ flipped parts ])


{-| Parts that move together. How they move is in the stylesheet, by name.
-}
moving : String -> List (Part msg) -> Part msg
moving name =
    grouped [ A.class name ]


grouped : List (Svg.Attribute msg) -> List (Part msg) -> Part msg
grouped attributes parts =
    { behind = [ Svg.g attributes (List.concatMap .behind parts) ]
    , front = [ Svg.g attributes (List.concatMap .front parts) ]
    }


rotation : Float -> Float -> Float -> String
rotation angle x y =
    "rotate(" ++ String.fromFloat angle ++ " " ++ pair x y ++ ")"


pair : Float -> Float -> String
pair x y =
    String.fromFloat x ++ " " ++ String.fromFloat y
