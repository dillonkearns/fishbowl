module MomentsScreen exposing (view)

{-| The page at /moments: a tank of phones that are all in the same room, the
steps to play through, and options to try. `Moments.elm` does the work.
-}

import Awards
import Html exposing (Html, a, button, div, fieldset, h1, h2, label, legend, li, nav, ol, output, p, section, span, text)
import Html.Attributes as Attr exposing (attribute, class, classList, id, style)
import Html.Events exposing (on, onClick, onInput)
import Html.Keyed
import Icon
import Json.Decode as Decode
import Medal
import Moments exposing (Beat, Kind(..), Option, Scenario)
import Titles
import Types exposing (..)


view : (FrontendModel -> Html FrontendMsg) -> Moments -> Html FrontendMsg
view inside moments =
    let
        chosen =
            Moments.scenario moments.moment

        script =
            Moments.beats moments
    in
    div [ class "moments" ]
        [ div [ class "moments-rail" ]
            [ h1 [] [ text "Key moments" ]
            , nav [ class "moments-list", attribute "aria-label" "Moments" ] (List.map (group chosen) (games Moments.scenarios))
            ]
        , div [ class "moments-main" ]
            [ div [ class "moment-about" ] [ h2 [] [ text chosen.title ], p [] [ text chosen.about ] ]
            , div [ class "moments-stage" ]
                [ tank inside moments
                , Html.map InMoments (transport script moments)
                ]
            , div [ class "moments-below" ]
                [ section []
                    [ h2 [] [ text "Steps" ]
                    , ol [ class "beats" ] (List.indexedMap (step moments.beat) script)
                    ]
                , section []
                    [ h2 [] [ text "Options" ]
                    , div [ class "options" ] (List.map (choose moments) (Moments.options moments))
                    ]
                ]
                |> Html.map InMoments
            ]
        ]


games : List Scenario -> List ( String, List Scenario )
games all =
    case all of
        [] ->
            []

        first :: _ ->
            let
                ( same, others ) =
                    List.partition (\it -> it.game == first.game) all
            in
            ( first.game, same ) :: games others


group : Scenario -> ( String, List Scenario ) -> Html msg
group chosen ( game, moments ) =
    div [ class "moments-group" ]
        (h2 [] [ text game ]
            :: List.map
                (\it ->
                    a
                        (classList [ ( "moment-link", True ), ( "chosen", it.slug == chosen.slug ) ]
                            :: Attr.href ("/moments/" ++ it.slug)
                            :: (if it.slug == chosen.slug then
                                    [ attribute "aria-current" "page" ]

                                else
                                    []
                               )
                        )
                        [ text it.title ]
                )
                moments
        )



-- THE PHONES


tank : (FrontendModel -> Html FrontendMsg) -> Moments -> Html FrontendMsg
tank inside moments =
    let
        shown =
            case List.filter (\phone -> Just phone.session == moments.only) moments.phones of
                [] ->
                    moments.phones

                one ->
                    one
    in
    Html.Keyed.node "div"
        [ classList [ ( "moments-tank", True ), ( "is-frozen", moments.frozen ) ] ]
        (List.map (\phone -> ( phone.session, drawPhone inside moments (List.member phone.session (List.map .session shown)) (scale moments.window shown phone) phone )) moments.phones)


{-| Side by side they are all to the same scale. On a phone the shared screen goes
on top, with everybody's phone in a row under it.
-}
scale : { width : Int, height : Int } -> List MomentPhone -> MomentPhone -> Float
scale window shown phone =
    let
        fit { across, down } { width, height } =
            min (toFloat across / toFloat width) (toFloat down / toFloat height)
    in
    clamp 0.2 1 <|
        if window.width >= 900 then
            fit { across = window.width - 372 - 20 * (List.length shown + 1), down = max 420 (window.height - 340) }
                { width = List.map .width shown |> List.sum
                , height = List.map .height shown |> List.maximum |> Maybe.withDefault 874
                }

        else if List.length shown == 1 then
            fit { across = window.width - 72, down = max 380 (window.height - 290) } { width = phone.width, height = phone.height }

        else if isWide phone then
            toFloat (window.width - 72) / toFloat phone.width

        else
            let
                abreast =
                    List.filter (not << isWide) shown |> List.length
            in
            toFloat (window.width - 72 - 12 * (abreast - 1)) / toFloat (abreast * phone.width)


isWide : MomentPhone -> Bool
isWide phone =
    phone.width > phone.height


{-| A phone out of sight keeps going, so nothing starts over when it comes back.
-}
drawPhone : (FrontendModel -> Html FrontendMsg) -> Moments -> Bool -> Float -> MomentPhone -> Html FrontendMsg
drawPhone inside moments isShown size phone =
    let
        px number =
            String.fromFloat number ++ "px"

        isOnly =
            moments.only == Just phone.session
    in
    div [ classList [ ( "phone", True ), ( "out-of-sight", not isShown ) ] ]
        [ div [ class "phone-box", style "width" (px (size * toFloat phone.width)), style "height" (px (size * toFloat phone.height)) ]
            [ div
                [ class "phone-glass"
                , attribute "data-scale" (String.fromFloat size)
                , styles
                    [ ( "width", px (toFloat phone.width) )
                    , ( "height", px (toFloat phone.height) )
                    , ( "transform", "scale(" ++ String.fromFloat size ++ ")" )
                    , ( "--dvh", px (toFloat phone.height / 100) )
                    , ( "--dvw", px (toFloat phone.width / 100) )
                    ]
                ]
                [ div [ class "phone-inside" ] [ Html.map (OnPhone phone.session >> InMoments) (inside phone.model) ] ]
            ]
        , button
            [ class "phone-label"
            , id ("only-" ++ phone.session)
            , attribute "aria-pressed"
                (if isOnly then
                    "true"

                 else
                    "false"
                )
            , onClick (InMoments (PressedOnly phone.session))
            ]
            [ text
                (if isOnly then
                    "Show every phone"

                 else
                    phone.label
                )
            ]
        ]


{-| Elm's `style` can't set variables.
-}
styles : List ( String, String ) -> Html.Attribute msg
styles pairs =
    attribute "style" (List.map (\( name, value ) -> name ++ ":" ++ value) pairs |> String.join ";")



-- THE SCRIPT


transport : List Beat -> Moments -> Html MomentsMsg
transport script moments =
    div [ class "transport" ]
        ([ button [ class "round", id "restart", attribute "aria-label" "Start again", onClick (PressedBeat 0) ] [ Icon.back ]
         , toggle { name = "freeze", on = moments.frozen, label = "Freeze", icon = Icon.pause, press = PressedFreeze }
         , toggle { name = "autoplay", on = moments.autoplay, label = "Play it all", icon = Icon.play, press = PressedAutoplay }
         , button [ class "primary", id "next-beat", onClick PressedNextBeat ]
            [ text
                (List.drop moments.beat script
                    |> List.head
                    |> Maybe.map (\beat -> "Next: " ++ beat.says)
                    |> Maybe.withDefault "Start again"
                )
            ]
         ]
            ++ (if moments.offScript then
                    [ p [ class "off-script" ] [ text "You're off the script now, so the next step may not do anything. Start again to get back on it." ] ]

                else
                    []
               )
        )


toggle : { name : String, on : Bool, label : String, icon : Html msg, press : msg } -> Html msg
toggle it =
    button
        [ classList [ ( "small", True ), ( "on", it.on ) ]
        , id it.name
        , attribute "aria-pressed"
            (if it.on then
                "true"

             else
                "false"
            )
        , onClick it.press
        ]
        [ it.icon, span [ class "toggle-label" ] [ text it.label ] ]


step : Int -> Int -> Beat -> Html MomentsMsg
step soFar index beat =
    let
        number =
            index + 1

        isDone =
            number <= soFar
    in
    li []
        [ button
            ([ classList [ ( "beat", True ), ( "done", isDone ) ]
             , id ("beat-" ++ String.fromInt number)
             , onClick (PressedBeat number)
             ]
                ++ (if number == soFar then
                        [ attribute "aria-current" "step" ]

                    else
                        []
                   )
            )
            [ span [ class "beat-mark" ]
                [ if isDone then
                    Icon.check

                  else
                    text (String.fromInt number)
                ]
            , span [] [ text beat.says ]
            ]
        ]



-- THE OPTIONS


choose : Moments -> Option -> Html MomentsMsg
choose moments option =
    let
        value =
            Moments.setting option.key (Moments.options moments) moments.options

        name =
            "option-" ++ option.key
    in
    case option.kind of
        Slider least most ->
            label [ class "option", Attr.for name ]
                [ span [ class "option-name" ] [ text option.label, output [] [ text (String.fromInt value |> String.replace "-" "−") ] ]
                , Html.input
                    [ Attr.type_ "range"
                    , id name
                    , Attr.min (String.fromInt least)
                    , Attr.max (String.fromInt most)
                    , Attr.value (String.fromInt value)
                    , styles [ ( "--full", String.fromFloat (100 * toFloat (value - least) / toFloat (max 1 (most - least))) ++ "%" ) ]
                    , onInput (String.toInt >> Maybe.withDefault value >> TurnedOption option.key)
                    , on "change" (Decode.succeed SettledOption)
                    ]
                    []
                ]

        Choice choices ->
            fieldset [ class "option" ]
                [ legend [ class "option-name" ] [ text option.label ]
                , div [ class "tabs" ]
                    (List.indexedMap
                        (\index choice -> pick option "tab" value index [ text choice ])
                        choices
                    )
                ]

        TitleChoice ->
            fieldset [ class "option option-wide" ]
                [ legend [ class "option-name" ] [ text option.label ]
                , div [ class "title-choices" ]
                    (pick option "title-choice as-earned" value 0 [ text "As earned" ]
                        :: List.indexedMap
                            (\index title -> pick option "title-choice" value (index + 1) [ Medal.view title, text (Titles.name title) ])
                            Awards.all
                    )
                ]


pick : Option -> String -> Int -> Int -> List (Html MomentsMsg) -> Html MomentsMsg
pick option names chosen index =
    button
        [ class names
        , classList [ ( "chosen", chosen == index ) ]
        , id ("option-" ++ option.key ++ "-" ++ Moments.choiceSlug option.kind index)
        , attribute "aria-pressed"
            (if chosen == index then
                "true"

             else
                "false"
            )
        , onClick (ChoseOption option.key index)
        ]
