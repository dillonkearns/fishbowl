module Medal exposing (view)

{-| A drawing for each title, made the same way as the creatures: one object, a
bold outline, and now and then a face. They have to read at 34px, so nothing
small matters.
-}

import Awards exposing (Title(..))
import Html exposing (Html)
import Ink exposing (Part, ball, dot, eye, form, ink, limb, line, mirrored, oval, shape, spikes, turned)
import Svg
import Svg.Attributes as A


view : Title -> Html msg
view title =
    Svg.svg [ A.viewBox "0 0 120 120", A.class "medal", A.style "overflow: visible" ] (Ink.draw (parts title))


coral : String
coral =
    "#ff7d69"


red : String
red =
    "#d8432f"


lagoon : String
lagoon =
    "#4db1f7"


kelp : String
kelp =
    "#6fce7d"


moon : String
moon =
    "#c3abff"


sun : String
sun =
    "#ffd23f"


gold : String
gold =
    "#e39a1c"


wood : String
wood =
    "#b9743a"


white : String
white =
    "#ffffff"


cream : String
cream =
    "#fff0c4"


steel : String
steel =
    "#c9d6de"


type alias Look =
    { x : Float, y : Float, size : Float, lid : String, top : Float, tilt : Float }


watching : Look -> Part msg
watching { x, y, size, lid, top, tilt } =
    eye { x = x, y = y, size = size, lid = lid, top = top, low = 0, tilt = tilt, look = ( 0, 1 ), pupil = 0.45 }


parts : Title -> List (Part msg)
parts title =
    case title of
        EvilGenius ->
            -- A light bulb with a plan
            [ form steel "M44 86h32v18c0 6-6 10-16 10s-16-4-16-10z"
            , line ink 2.8 "M46 95h28M47 104h26"
            , form sun "M60 8c24 0 40 17 40 38 0 20-14 26-20 42H40C34 72 20 66 20 46 20 25 36 8 60 8z"
            , shape "#fff3b8" "M34 30c4-8 11-12 18-13-6 5-11 11-13 19z"
            , watching { x = 44, y = 48, size = 11, lid = gold, top = 0.42, tilt = 20 }
            , watching { x = 76, y = 48, size = 11, lid = gold, top = 0.42, tilt = -20 }
            , line ink 3.4 "M42 68c10 9 26 9 36 0"
            ]

        SlowBurn ->
            -- A candle that has been at it for a while
            [ form coral "M60 4c13 14 19 23 19 32 0 11-8 18-19 18s-19-7-19-18C41 27 47 18 60 4z"
            , shape sun "M60 22c7 8 10 13 10 18 0 7-4 11-10 11s-10-4-10-11c0-5 3-10 10-18z"
            , line ink 3 "M60 48v14"
            , form steel "M18 96h84c0 11-10 18-22 18H40c-12 0-22-7-22-18z"
            , form cream "M38 62c8-5 36-5 44 0v36H38z"
            , form white "M36 60c10-6 38-6 48 0 3 6 1 18-4 18s-4-9-8-9-3 22-9 22-4-20-9-20-3 12-9 12-11-13-9-23z"
            ]

        BuzzerBeater ->
            -- An alarm clock going off
            [ limb ink 7 "M36 98l-10 13M84 98l10 13"
            , mirrored [ turned -32 34 22 [ form coral "M16 28c0-14 8-20 18-20s18 6 18 20z" ] ]
            , ball red 60 64 42
            , dot white 60 64 32
            , line ink 5 "M60 64V42M60 64l15 9"
            , dot ink 60 64 5
            , line ink 3 "M60 36v2M88 64h-2M60 92v-2M32 64h2"
            ]

        PickyEater ->
            -- One rejected broccoli, held at a distance
            [ limb steel 9 "M60 114V74"
            , form steel "M36 40h8v18h9V40h14v18h9V40h8v22c0 12-10 18-24 18s-24-6-24-18z"
            , form "#a7dd8d" "M50 36h20l4 26H46z"
            , form "#3fa65a" "M60 4c10 0 16 5 18 11 12-1 20 7 18 17-2 11-14 14-22 9-8 7-20 7-28 0-8 5-20 2-22-9-2-10 6-18 18-17C44 9 50 4 60 4z"
            , dot "#2f8a48" 42 28 3.4
            , dot "#2f8a48" 60 20 3.4
            , dot "#2f8a48" 78 29 3.4
            , dot "#2f8a48" 60 36 3.4
            ]

        OnARoll ->
            -- Sushi, naturally
            [ form "#1f4a3a" "M12 48v30c0 18 22 30 48 30s48-12 48-30V48z"
            , line "#2f6b55" 3 "M26 78v14M44 86v14M76 86v14M94 78v14"
            , form white "M60 18c28 0 48 13 48 31S88 80 60 80 12 67 12 49s20-31 48-31z"
            , form coral "M58 33c14-2 24 5 24 14s-10 17-24 16-20-7-20-15 8-14 20-15z"
            , shape kelp "M42 46c6-8 15-9 20-6-3 8-12 11-20 6z"
            , line white 3 "M62 55c6 1 11-1 14-5"
            , line "#c9d6de" 3 "M28 42l5 2M90 38l-4 4M30 62l5-2M88 62l-5-3M58 71l4 1"
            ]

        TheCloser ->
            -- The jar nobody else could open
            [ form "#bfeaf6" "M30 42h60c8 6 10 12 10 20v38c0 8-6 13-14 13H34c-8 0-14-5-14-13V62c0-8 2-14 10-20z"
            , form kelp "M36 62c10-7 18 2 18 16s-3 26-11 26-13-34-7-42z"
            , form "#4fae60" "M66 58c11-3 18 8 16 24s-8 24-15 22-10-42-1-46z"
            , dot "#3f9450" 40 76 2.6
            , dot "#3f9450" 45 90 2.6
            , dot "#2f8a48" 72 72 2.6
            , dot "#2f8a48" 73 90 2.6
            , turned -14 60 22 [ form red "M30 10h60c7 0 9 5 9 11s-2 11-9 11H30c-7 0-9-5-9-11s2-11 9-11z", line "#a92d1e" 3 "M38 14v14M52 14v14M68 14v14M82 14v14" ]
            ]

        QuickCatch ->
            -- Hook, line and fish
            [ form coral "M104 70C94 44 66 36 46 48c-8 4-14 9-18 15L6 44c4 16 4 36 0 52l22-18c16 24 60 30 76-8z"
            , form "#e8593a" "M50 47c4-12 18-18 32-15-3 5-4 9-3 13-10-3-20-2-29 2z"
            , shape "#ffb3a4" "M38 76c16 12 38 14 54 2-10 18-40 18-54-2z"
            , line red 3.4 "M52 58c5 6 5 14 0 20M20 62l6 6M20 78l6-6"
            , watching { x = 78, y = 60, size = 10, lid = red, top = 0, tilt = 0 }
            , limb steel 6 "M108 4v64c0 14-18 15-18 3"
            ]

        FastestFins ->
            [ turned -14 38 60 [ form lagoon "M28 40h22l14 62c1 7-4 11-9 8l-7-5-9 7-9-7-7 5c-5 3-10-1-9-8z", line "#1f8fcb" 3.6 "M34 60l-6 36M39 60v40M44 60l6 36", form ink "M26 18c0-10 26-10 26 0v26H26z" ]
            , turned 14 82 60 [ form sun "M70 40h22l14 62c1 7-4 11-9 8l-7-5-9 7-9-7-7 5c-5 3-10-1-9-8z", line gold 3.6 "M76 60l-6 36M81 60v40M86 60l6 36", form ink "M68 18c0-10 26-10 26 0v26H68z" ]
            ]

        MindReader ->
            -- A crystal ball, looking back
            [ form gold "M30 90h60l10 22H20z"
            , line "#b87613" 3 "M32 101h56"
            , ball moon 60 52 44
            , shape "#e6dbff" "M28 40c4-13 14-20 26-22-9 7-15 15-17 26z"
            , shape white "M26 58c18-24 50-24 68 0-18 20-50 20-68 0z"
            , ball "#6a43bd" 60 57 13
            , dot ink 60 57 6
            , dot white 64 53 3
            ]

        SoftTouch ->
            -- A pillow
            [ form "#ffc4e3" "M16 26c10 5 20 6 44 6s34-1 44-6c8-2 12 4 9 11-4 9-5 14-5 25s1 16 5 25c3 7-1 13-9 11-10-5-20-6-44-6s-34 1-44 6c-8 2-12-4-9-11 4-9 5-14 5-25s-1-16-5-25c-3-7 1-13 9-11z"
            , line "#e889b8" 3.4 "M22 36l12 9M98 36l-12 9M22 88l12-9M98 88l-12-9"
            , line ink 3.6 "M36 58c4 5 11 5 15 0M69 58c4 5 11 5 15 0M55 72c3 3 7 3 10 0"
            ]

        LikeClockwork ->
            -- A metronome
            [ form wood "M44 10h32l24 100H20z"
            , form cream "M49 22h22l12 56H37z"
            , line "#c9a86a" 3 "M54 34h12M52 46h16M50 58h20"
            , limb steel 5 "M60 84L86 16"
            , turned 21 78 36 [ form coral "M69 28h18l-3 16H72z" ]
            , form "#8f5426" "M27 80h66l7 30H20z"
            ]

        CleanPlate ->
            [ limb steel 7 "M12 58v52M108 58v52"
            , form steel "M4 12h4v20h3V12h3v20h3V12h4v26c0 6-4 10-9 10s-8-4-8-10z"
            , form steel "M108 10c8 8 10 28 6 50h-10V18c0-4 1-7 4-8z"
            , ball white 60 62 38
            , dot "#dff1f6" 60 62 25
            , shape sun "M60 40c2 14 8 20 22 22-14 2-20 8-22 22-2-14-8-20-22-22 14-2 20-8 22-22z"
            ]

        MostlyHarmless ->
            -- A rubber duck
            [ form sun "M14 62c-4-8 4-12 10-6 8 8 18 10 28 8h36c14 0 22 10 18 24-4 16-20 24-46 24S14 104 12 84c-1-8 0-14 2-22z"
            , ball sun 72 38 28
            , form "#ff9a3d" "M94 36c10-4 20-2 22 3 1 7-10 12-22 10z"
            , line "#c77412" 2.6 "M97 42h14"
            , line gold 4 "M34 84c10 12 30 12 40 0"
            , dot ink 78 31 5.4
            , dot white 80 29 1.8
            ]

        SecretWeapon ->
            -- Whatever is in the briefcase
            [ limb ink 7 "M44 36V24c0-6 4-9 9-9h14c5 0 9 3 9 9v12"
            , form "#8f5426" "M16 34h88c6 0 10 4 10 10v52c0 6-4 10-10 10H16c-6 0-10-4-10-10V44c0-6 4-10 10-10z"
            , shape "#75401a" "M8 62h104v7H8z"
            , form sun "M48 56h24v20H48z"
            , line ink 3.4 "M60 63v6"
            , line "#c98a52" 3.4 "M18 46v8M18 46h8M102 46v8M102 46h-8"
            ]

        Daredevil ->
            -- A stunt helmet
            [ form red "M14 72C10 36 32 10 62 10c30 0 48 24 46 56l-4 34c-1 8-6 12-14 12H44c-18 0-28-18-30-40z"
            , shape sun "M50 11c8-2 18-2 26 1l-4 34H52z"
            , form "#24476b" "M46 50h62l-3 32H54c-10 0-14-8-13-18 0-8 1-14 5-14z"
            , shape "#7fa6c9" "M56 57h20l-9 18H54c-5-5-3-14 2-18z"
            , line ink 3.2 "M58 96h38"
            ]

        WorthAShot ->
            -- A banana peel, already stepped on
            [ form sun "M52 40C36 48 18 66 8 92c-2 7 4 11 10 7 14-9 28-16 40-19z"
            , form sun "M68 40c16 8 34 26 44 52 2 7-4 11-10 7-14-9-28-16-40-19z"
            , form "#ffe07a" "M50 36h20c6 24 6 48-2 72-3 7-13 7-16 0-8-24-8-48-2-72z"
            , form gold "M52 12l14-4 4 30c-4 6-16 6-20 0z"
            , line gold 3 "M60 54v38M36 66L22 86M84 66l14 20"
            ]

        PokerFace ->
            [ turned 14 70 60 [ form red "M38 12h52c5 0 8 3 8 8v80c0 5-3 8-8 8H38c-5 0-8-3-8-8V20c0-5 3-8 8-8z" ]
            , turned -7
                54
                60
                [ form white "M26 10h56c5 0 8 3 8 8v84c0 5-3 8-8 8H26c-5 0-8-3-8-8V18c0-5 3-8 8-8z"
                , shape red "M32 20c3-5 10-2 8 4-1 4-5 6-8 9-3-3-7-5-8-9-2-6 5-9 8-4z"
                , shape red "M76 100c3 5 10 2 8-4-1-4-5-6-8-9-3 3-7 5-8 9-2 6 5 9 8 4z"
                , watching { x = 40, y = 56, size = 10, lid = steel, top = 0.52, tilt = 0 }
                , watching { x = 68, y = 56, size = 10, lid = steel, top = 0.52, tilt = 0 }
                , line ink 3.8 "M44 78h20"
                ]
            ]

        Ghost ->
            [ form white "M60 8c26 0 40 18 40 42v54c0 8-8 9-13 2-5-7-10-6-14 1s-10 7-13 0-9-7-13 0-9 8-14 1-13-10-13 2V50C20 26 34 8 60 8z"
            , oval ink 46 46 6 9 0
            , oval ink 74 46 6 9 0
            , oval ink 60 68 7 9 0
            , oval "#ffc4e3" 34 60 6 4 0
            , oval "#ffc4e3" 86 60 6 4 0
            ]

        KnowsTooMuch ->
            -- Somebody at the keyhole
            [ form gold "M60 6c26 0 42 16 42 40 0 16-6 24-6 34v24c0 6-4 10-10 10H34c-6 0-10-4-10-10V80c0-10-6-18-6-34C18 22 34 6 60 6z"
            , shape ink "M60 20c18 0 30 12 30 28 0 10-5 18-13 23l7 31H36l7-31c-8-5-13-13-13-23 0-16 12-28 30-28z"
            , watching { x = 60, y = 48, size = 20, lid = "#8a60de", top = 0.24, tilt = 8 }
            ]

        OpenBook ->
            [ form red "M6 28c20-8 40-6 54 4 14-10 34-12 54-4v76c-20-6-40-4-54 6-14-10-34-12-54-6z"
            , form white "M14 20c18-6 34-3 46 8v70c-12-9-28-11-46-6z"
            , form white "M106 20c-18-6-34-3-46 8v70c12-9 28-11 46-6z"
            , line "#9db4c4" 3.4 "M24 36c9-2 18 0 26 5M24 50c9-2 18 0 26 5M24 64c9-2 18 0 26 5M96 36c-9-2-18 0-26 5M96 50c-9-2-18 0-26 5M96 64c-9-2-18 0-26 5"
            ]

        HouseholdName ->
            -- A star who won't be photographed
            [ form sun "M60 4l16 33 37 5-27 26 7 37-33-18-33 18 7-37L7 42l37-5z"
            , line ink 5 "M28 50h64"
            , form ink "M30 47h27v9c0 9-6 14-14 14s-13-5-13-14zM63 47h27v9c0 9-6 14-13 14s-14-5-14-14z"
            , line white 3 "M36 53l5 7M70 53l5 7"
            , line ink 3.4 "M52 78c5 4 11 4 16 0"
            ]

        QuickDraw ->
            -- A water pistol
            [ form lagoon "M8 30h84c6 0 10 4 10 10v12c0 6-4 10-10 10H66c0 8-4 12-12 12h-8l-6 32c-1 5-4 6-8 6H18c-5 0-7-3-6-8l8-42H8z"
            , form coral "M22 14h40c5 0 7 3 7 8v8H15v-8c0-5 2-8 7-8z"
            , form sun "M98 38h10v16H98z"
            , line "#1f8fcb" 4 "M22 46h40"
            , line ink 3.4 "M48 62c0 5-1 8-4 11"
            , dot "#1f8fcb" 116 74 4
            , dot "#1f8fcb" 112 88 3
            ]

        WideNet ->
            [ limb wood 9 "M54 70L18 110"
            , form "#dff6fb" "M40 26c14-22 52-24 66-2 12 20 4 46-14 58-14 8-34 6-46-6S28 44 40 26z"
            , line lagoon 3 "M52 24l40 56M70 16l34 46M38 44l36 42M98 22L50 76M108 40L66 86M80 12L38 60"
            , limb coral 6 "M40 26c14-22 52-24 66-2 12 20 4 46-14 58-14 8-34 6-46-6S28 44 40 26z"
            ]

        Bloodhound ->
            -- A magnifying glass, on the scent
            [ limb wood 13 "M80 80l28 28"
            , ball "#dff6fb" 50 50 40
            , oval "#8f5426" 50 66 12 10 0
            , oval "#8f5426" 32 50 6 8 -18
            , oval "#8f5426" 44 40 6 8.5 -6
            , oval "#8f5426" 57 40 6 8.5 6
            , oval "#8f5426" 69 50 6 8 18
            , limb gold 7 "M50 10a40 40 0 1 0 .1 0z"
            ]

        FashionablyLate ->
            -- A bow tie, slightly askew
            [ turned -10
                60
                60
                [ form "#6a43bd" "M56 50C42 34 22 24 10 28c-6 14-6 50 0 64 12 4 32-6 46-22zM64 50c14-16 34-26 46-22 6 14 6 50 0 64-12 4-32-6-46-22z"
                , dot moon 22 46 4
                , dot moon 24 74 4
                , dot moon 38 60 4
                , dot moon 98 46 4
                , dot moon 96 74 4
                , dot moon 82 60 4
                , form "#8a60de" "M50 44h20c4 0 6 3 6 8v16c0 5-2 8-6 8H50c-4 0-6-3-6-8V52c0-5 2-8 6-8z"
                ]
            ]

        HereComesTheJudge ->
            -- A gavel
            [ form wood "M10 94h64c6 0 8 3 8 8s-2 9-8 9H10c-6 0-8-4-8-9s2-8 8-8z"
            , turned 38
                58
                44
                [ limb wood 9 "M62 44h56"
                , form "#8f5426" "M36 16h28v56H36z"
                , form gold "M32 10h36c4 0 5 3 5 6s-1 6-5 6H32c-4 0-5-3-5-6s1-6 5-6zM32 66h36c4 0 5 3 5 6s-1 6-5 6H32c-4 0-5-3-5-6s1-6 5-6z"
                ]
            ]

        HereForTheSnacks ->
            -- Popcorn
            [ form cream "M30 46C18 44 16 30 26 25c0-12 14-16 21-9 6-10 22-10 27 0 8-6 21-1 20 10 11 4 10 19-3 21z"
            , line gold 3 "M38 34c2-5 7-6 10-3M58 26c3-4 8-3 10 1M76 36c3-4 7-4 10-1"
            , form white "M20 44h80l-10 68H30z"
            , shape red "M31 45h13l3 66H37zM54 45h13l-1 66h-11zM77 45h13l-7 66H73z"
            , line ink 2.8 "M20 44h80"
            ]

        Lighthouse ->
            [ form sun "M56 45L4 24v42zM64 45l52-21v42z"
            , form white "M42 54h36l8 58H34z"
            , shape coral "M40.5 72h39l2 16h-43z"
            , form sun "M44 34h32v22H44z"
            , form coral "M38 34L60 12l22 22z"
            , line ink 4 "M42 55h36"
            ]

        SpotOn ->
            [ ball coral 60 60 48
            , dot white 60 60 34
            , dot coral 60 60 20
            , dot ink 60 60 8
            ]

        HomingPigeon ->
            -- It knows the way, and doesn't think much of it
            [ form "#8fa9bd" "M30 66C14 72 6 86 4 104c18 2 32-4 42-14z"
            , form "#b9cbd8" "M96 44c0 36-14 62-46 62-20 0-32-14-28-32 4-16 24-16 32-32 4-10 6-28 22-28 12 0 20 12 20 30z"
            , shape kelp "M57 38c10 8 26 10 38 5 1 6 0 12-2 17-14 3-30 0-40-9 2-4 3-8 4-13z"
            , line "#6d8ba1" 5 "M36 76c12 8 26 8 38 0M40 90c9 5 18 5 27 0"
            , form gold "M94 28l20 8-20 8z"
            , watching { x = 82, y = 32, size = 9, lid = "#8fa9bd", top = 0.4, tilt = 8 }
            , line gold 5 "M44 106v10M60 106v10"
            ]

        TreasureMap ->
            [ form cream "M8 24l34-12 36 12 34-12v82l-34 12-36-12-34 12z"
            , shape "#f0d695" "M42 12l36 12v82L42 94z"
            , line "#b9743a" 6 "M22 82c6-18 14-4 20-20s16-16 24-8"
            , line red 9 "M78 42l20 20M98 42L78 62"
            ]

        Cannonball ->
            [ form "#7fd0ee" "M8 106c4-26 14-22 18-36 8 10 8 18 14 22 2-10 8-14 6-26 12 8 14 18 14 26 6-8 14-12 14-26 8 8 10 18 8 28 8-6 12-14 20-22 0 14 8 20 12 34z"
            , ball "#5b7389" 60 40 31
            , line white 6 "M42 34c3-8 8-11 15-12"
            ]

        DeepThinker ->
            -- An hourglass that has only just been turned over
            [ form "#dff6ff" "M28 16h64c0 24-20 34-24 44 4 10 24 20 24 44H28c0-24 20-34 24-44-4-10-24-20-24-44z"
            , shape sun "M35 30h50c-5 12-15 18-20 27h-10c-5-9-15-15-20-27zM46 100c2-6 8-8 14-10 6 2 12 4 14 10z"
            , line sun 4 "M60 56v36"
            , form wood "M20 6h80v12H20zM20 102h80v12H20z"
            ]

        DeepEnd ->
            -- An old diving helmet
            [ form "#f0c078" "M50 6h20v18H50z"
            , ball "#e0924f" 60 56 39
            , shape "#bd6d33" "M78 22a39 39 0 0 1 6 66H70c14-16 18-42 8-66z"
            , form "#f0c078" "M18 90h84c6 0 6 20 0 20H18c-6 0-6-20 0-20z"
            , ball "#eafafb" 60 56 25
            , watching { x = 50, y = 54, size = 9, lid = "#9fd6e4", top = 0.4, tilt = 0 }
            , watching { x = 70, y = 54, size = 9, lid = "#9fd6e4", top = 0.4, tilt = 0 }
            , line ink 3.4 "M52 69c5 3 11 3 16 0"
            ]

        ShallowEnd ->
            -- A rubber ring, nowhere near anything deep
            [ ball white 60 60 48
            , shape coral "M60 12a48 48 0 0 1 34 14L74 46a20 20 0 0 0-14-6zM108 60a48 48 0 0 1-14 34L74 74a20 20 0 0 0 6-14zM60 108a48 48 0 0 1-34-14l20-20a20 20 0 0 0 14 6zM12 60a48 48 0 0 1 14-34l20 20a20 20 0 0 0-6 14z"
            , ball lagoon 60 60 20
            , line white 4 "M50 61c4-5 7-5 10 0s6 5 10 0"
            ]

        ColdFeet ->
            [ form "#dff6ff" "M12 86h96v24H12z"
            , form lagoon "M22 18h26v46l12 12v14H18zM72 18h26l4 72H60V76l12-12z"
            , shape white "M22 28h26v11H22zM72 28h26v11H72z"
            , line "#9fd6e4" 4 "M24 100h22M66 102h30"
            ]

        ShowPony ->
            -- A rosette
            [ form red "M42 66L28 114l16-7 10 11 10-46zM78 66l14 48-16-7-10 11-10-46z"
            , spikes coral { x = 60, y = 46, from = 34, to = 43, count = 16, width = 0.2, start = 0 }
            , ball coral 60 46 35
            , ball white 60 46 24
            , shape sun "M60 28l5.4 11.4 12.6 1.6-9.2 8.6 2.4 12.4L60 56l-11.2 6 2.4-12.4L42 41l12.6-1.6z"
            ]

        NoDrama ->
            -- A nice cup of tea
            [ line "#8fb4c4" 4 "M44 28c-6-7 5-11 0-18M62 28c-6-7 5-11 0-18"
            , limb white 8 "M88 54c22-6 24 28-6 28"
            , form white "M16 42h74v28c0 18-14 30-37 30S16 88 16 70z"
            , oval "#b9743a" 53 45 30 5 0
            , shape kelp "M46 62c8-3 16 1 18 10-9 4-17 0-18-10z"
            , form steel "M10 98h86c0 8-8 13-18 13H28c-10 0-18-5-18-13z"
            ]
