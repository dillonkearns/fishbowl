module MomentTests exposing (suite)

{-| The parts of the key moments page that don't need any phones: fitting the
app's styles to a phone drawn on a page, and links to a moment.
-}

import DeepStyle
import Expect
import Moments
import MomentsStyle
import Style
import Test exposing (Test, describe, test)
import ThingsStyle


suite : Test
suite =
    describe "Key moments"
        [ describe "Styles for a phone on a page"
            [ test "the window's height becomes the phone's" <|
                \_ ->
                    MomentsStyle.onAPhone ".a { height: 100dvh; font-size: min(52cqi, 10.5dvh); width: min(94vw, 460px); }"
                        |> Expect.equal ".a { height: calc(100 * var(--dvh)); font-size: min(52cqi, calc(10.5 * var(--dvh))); width: min(calc(94 * var(--dvw)), 460px); }"
            , test "questions about the window are asked about the phone, and others are left alone" <|
                \_ ->
                    MomentsStyle.onAPhone "@media (min-width: 720px) and (max-height: 720px) { } @media (hover: hover) { }"
                        |> Expect.equal "@container phone (min-width: 720px) and (max-height: 720px) { } @media (hover: hover) { }"
            , test "nothing in the real styles is missed" <|
                \_ ->
                    MomentsStyle.onAPhone (Style.css ++ ThingsStyle.css)
                        |> Expect.all
                            [ String.contains "dvh;" >> Expect.equal False
                            , String.contains "0dvh" >> Expect.equal False
                            , String.contains "@media (m" >> Expect.equal False
                            ]
            , test "the page's own styles can't change what is on the phones" <|
                \_ ->
                    let
                        app =
                            Style.css ++ ThingsStyle.css ++ DeepStyle.css

                        -- The first class of every rule, which decides where it applies.
                        ownClasses =
                            String.lines MomentsStyle.css
                                |> List.map String.trim
                                |> List.filter (String.startsWith ".")
                                |> List.map (String.dropLeft 1 >> letters)

                        letters text =
                            case String.uncons text of
                                Just ( c, rest ) ->
                                    if Char.isAlphaNum c || c == '-' then
                                        String.cons c (letters rest)

                                    else
                                        ""

                                Nothing ->
                                    ""

                        isInApp name =
                            List.any (\after -> String.contains ("." ++ name ++ after) app) [ " ", ".", ":", ",", ">" ]
                    in
                    List.filter isInApp ownClasses |> Expect.equal []
            ]
        , describe "Links"
            [ test "a link has only the options that were changed" <|
                \_ -> Moments.fromQuery "pulls-ahead" "beat=2&words=7&teams=2" |> Moments.toLink |> Expect.equal "/moments/pulls-ahead?beat=2&words=7"
            , test "choices are spelled out" <|
                \_ -> Moments.fromQuery "titles" "title=evil-genius" |> Moments.toLink |> Expect.equal "/moments/titles?title=evil-genius"
            , test "nonsense is ignored, and numbers are kept in range" <|
                \_ -> Moments.fromQuery "nowhere" "beat=x&words=700&colour=red" |> Moments.toLink |> Expect.equal "/moments/pulls-ahead?words=9"
            ]
        ]
