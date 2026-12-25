module Icon exposing (back, check, close, down, minus, pause, pencil, play, plus, share, skip, soundOff, soundOn, tools, up)

import Html exposing (Html)
import Svg
import Svg.Attributes as A


icon : String -> Html msg
icon d =
    Svg.svg
        [ A.viewBox "0 0 24 24", A.class "icon", A.fill "none", A.stroke "currentColor", A.strokeWidth "2.75", A.strokeLinecap "round", A.strokeLinejoin "round" ]
        [ Svg.path [ A.d d ] [] ]


back : Html msg
back =
    icon "M8 5 3.5 9.5 8 14M4 9.5h10a5.5 5.5 0 0 1 0 11h-3"


check : Html msg
check =
    icon "M4.5 12.5l5 5 10-11"


close : Html msg
close =
    icon "M6 6l12 12M18 6 6 18"


minus : Html msg
minus =
    icon "M5 12h14"


pause : Html msg
pause =
    icon "M8.5 5.5v13M15.5 5.5v13"


play : Html msg
play =
    icon "M8 5l11 7-11 7z"


plus : Html msg
plus =
    icon "M12 5v14M5 12h14"


pencil : Html msg
pencil =
    icon "M5 19l1-4.5L16.5 4 20 7.5 9.5 18zM14 6.5l3.5 3.5"


soundOff : Html msg
soundOff =
    icon "M4 9.5h3.5L12 5.5v13l-4.5-4H4zM16 9.5l5 5M21 9.5l-5 5"


soundOn : Html msg
soundOn =
    icon "M4 9.5h3.5L12 5.5v13l-4.5-4H4zM15.5 9.5c1.3 1.5 1.3 3.5 0 5M18.5 7c2.7 3 2.7 7 0 10"


share : Html msg
share =
    icon "M12 15V3.5M7.5 7.5 12 3l4.5 4.5M7 11.5H5.5v9h13v-9H17"


skip : Html msg
skip =
    icon "M5 6l7 6-7 6zM13 6l7 6-7 6z"


tools : Html msg
tools =
    icon "M4 7h9M18 7h2M4 17h2M11 17h9M15.5 4.5v5M8.5 14.5v5"


up : Html msg
up =
    icon "M12 19V5M6 11l6-6 6 6"


down : Html msg
down =
    icon "M12 5v14M6 13l6 6 6-6"
