module Card exposing (signed)

{-| The way this game says that somebody wrote something. "The Card" in PRODUCT.md
has the grammar. The creature and the name are the whole signature, and whoever
else had a hand in it is a sticker on top.
-}

import Creature
import Hats exposing (Hat)
import Html exposing (Html, b, div, p, span, text)
import Html.Attributes exposing (class, classList)
import Icon
import Svg
import Svg.Attributes as A


type alias Person a =
    { a | name : String, emblem : Int, hat : Maybe Hat }


{-| A new card acts out its signing. Somebody who has left has no creature any more, only a name.
-}
signed : { words : String, owner : Maybe (Person a), sticker : Maybe (Maybe (Person a)) } -> Html msg
signed { words, owner, sticker } =
    div
        [ classList
            [ ( "sign", True )
            , ( "sealed", sticker /= Nothing )
            , ( "long", String.length words > 45 )
            , ( "longest", String.length words > 90 )
            , ( "ownerless", owner == Nothing )
            ]
        ]
        [ case owner of
            Just person ->
                div [ class "sign-holder" ] [ div [ class "sign-creature" ] [ Creature.wearing person ] ]

            Nothing ->
                text ""
        , div [ class "sign-sheet" ] [ p [ class "sign-words" ] [ text words ] ]
        , case owner of
            Just person ->
                span [] [ paw "left" person, paw "right" person ]

            Nothing ->
                text ""
        , nameOf owner |> signature
        , case sticker of
            Just who ->
                seal who

            Nothing ->
                text ""
        ]


nameOf : Maybe (Person a) -> String
nameOf =
    Maybe.map .name >> Maybe.withDefault "Someone who left"


signature : String -> Html msg
signature name =
    b [ class "sign-name" ] [ span [] [ text name ], unseen " wrote this." ]


paw : String -> Person a -> Html msg
paw side person =
    span [ class ("sign-paw " ++ side), Html.Attributes.style "background" (Creature.paws person.emblem) ] []


{-| The green check that the judge taps, grown up.
-}
seal : Maybe (Person a) -> Html msg
seal who =
    div [ class "seal" ]
        [ Svg.svg [ A.viewBox "0 0 200 200", A.class "seal-edge", Html.Attributes.attribute "aria-hidden" "true" ]
            [ Svg.path [ A.d "M186.0 100.0A21 21 0 0 1 177.5 137.3A21 21 0 0 1 153.6 167.2A21 21 0 0 1 119.1 183.8A21 21 0 0 1 80.9 183.8A21 21 0 0 1 46.4 167.2A21 21 0 0 1 22.5 137.3A21 21 0 0 1 14.0 100.0A21 21 0 0 1 22.5 62.7A21 21 0 0 1 46.4 32.8A21 21 0 0 1 80.9 16.2A21 21 0 0 1 119.1 16.2A21 21 0 0 1 153.6 32.8A21 21 0 0 1 177.5 62.7A21 21 0 0 1 186.0 100.0z", A.fill "#ffffff", A.stroke "#0b2545", A.strokeWidth "4" ] []
            , Svg.path [ A.d "M175.0 100.0A18.5 18.5 0 0 1 167.6 132.5A18.5 18.5 0 0 1 146.8 158.6A18.5 18.5 0 0 1 116.7 173.1A18.5 18.5 0 0 1 83.3 173.1A18.5 18.5 0 0 1 53.2 158.6A18.5 18.5 0 0 1 32.4 132.5A18.5 18.5 0 0 1 25.0 100.0A18.5 18.5 0 0 1 32.4 67.5A18.5 18.5 0 0 1 53.2 41.4A18.5 18.5 0 0 1 83.3 26.9A18.5 18.5 0 0 1 116.7 26.9A18.5 18.5 0 0 1 146.8 41.4A18.5 18.5 0 0 1 167.6 67.5A18.5 18.5 0 0 1 175.0 100.0z", A.fill "#62e39b" ] []
            ]
        , case who of
            Just person ->
                div [ class "seal-face" ] [ Creature.wearing person ]

            Nothing ->
                text ""
        , b [ class "seal-name" ] [ Icon.check, span [] [ text (nameOf who) ], unseen " guessed it." ]
        ]


{-| The drawing says who did what. Somebody listening to the page needs the words.
-}
unseen : String -> Html msg
unseen words =
    span [ class "unseen" ] [ text words ]
