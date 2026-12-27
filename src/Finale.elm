module Finale exposing (Moment(..), isDone, momentNow, screen, shown, sounds, winsSoFar, withCrown)

{-| The end of a game, the same for every game. The scores count up together,
then the winners surface, then everybody gets a title, one at a time.

Each phone runs through it by itself from the moment it saw the game end. A
phone that wasn't there for that goes straight to the last screen.

-}

import Awards exposing (Award)
import Bowl
import Creature
import Game
import Hats exposing (Look)
import Html exposing (Html, button, div, h1, h2, h3, p, span, text)
import Html.Attributes as Attr exposing (class, classList, id)
import Html.Events exposing (onClick)
import Html.Keyed
import Medal
import RoomView exposing (Crowning, RoomView)
import Sounds exposing (Sound(..))
import Titles
import Types exposing (FrontendModel, FrontendMsg(..))
import Ui


type Moment
    = -- How long the count has been going.
      Counting Int
    | Cheering
    | -- The title comes first, then whose it is.
      Revealing { place : Int, named : Bool }
    | Done


{-| How long the count takes. The bubbles in elm-pkg-js-includes.js take this
long too.
-}
countMs : Int
countMs =
    2600


{-| Time to enjoy the winner.
-}
cheerMs : Int
cheerMs =
    3400


{-| A big group goes a little faster, so that nobody waits forever.
-}
titleMs : Int -> Int
titleMs people =
    clamp 2800 4000 (26000 // max 1 people)


{-| Long enough to look around the room.
-}
suspenseMs : Int
suspenseMs =
    1400


momentAfter : Int -> Int -> Moment
momentAfter people passed =
    let
        revealing =
            passed - countMs - cheerMs

        place =
            revealing // titleMs people
    in
    if passed < countMs then
        Counting passed

    else if people > 0 && revealing < 0 then
        Cheering

    else if place < people then
        Revealing { place = place, named = modBy (titleMs people) revealing >= suspenseMs }

    else
        Done


{-| Where this phone has got to in the ending.
-}
momentNow : FrontendModel -> RoomView -> Moment
momentNow model room =
    case model.finaleFrom of
        Just from ->
            momentAfter (List.length room.awards) (model.now - from)

        Nothing ->
            Done


{-| The crown moves once the count is over, since it would give away who won.
-}
withCrown : FrontendModel -> RoomView -> RoomView
withCrown model room =
    case momentNow model room of
        Counting _ ->
            room

        _ ->
            RoomView.crowned room


isDone : { from : Int, now : Int } -> RoomView -> Bool
isDone { from, now } room =
    momentAfter (List.length room.awards) (now - from) == Done


{-| A plop for each title, then the voice of whoever got it. Only the latest, in
case this screen was in the background for a while.
-}
sounds : { from : Int, before : Int, now : Int } -> RoomView -> List Sound
sounds { from, before, now } room =
    let
        people =
            List.length room.awards

        cues place award =
            let
                start =
                    from + countMs + cheerMs + place * titleMs people
            in
            ( start, Pop )
                :: (case Ui.findPerson room (Just award.player) of
                        Just person ->
                            [ ( start + suspenseMs, Voice person.emblem 0 ) ]

                        Nothing ->
                            []
                   )
    in
    List.indexedMap cues room.awards
        |> List.concat
        |> List.filter (\( when, _ ) -> before < when && when <= now)
        |> List.reverse
        |> List.take 1
        |> List.map Tuple.second


shown : Maybe Int -> Int -> Int
shown so_far total =
    case so_far of
        Just count ->
            min count total

        Nothing ->
            total


{-| `best` is the highest score. While it counts, everybody climbs at the same
speed, so whoever is behind stops first.
-}
screen :
    FrontendModel
    -> RoomView
    ->
        { best : Int
        , title : String
        , tint : String
        , creatures : List Look
        , next : List (Html FrontendMsg)
        , scores : Maybe Int -> Html FrontendMsg
        , story : Html FrontendMsg
        }
    -> Html FrontendMsg
screen model room ending =
    let
        moment =
            momentNow model room

        -- Somebody who already had the crown just keeps it on.
        changesHands =
            Maybe.map .takes room.crowning == Just True

        winner after =
            div [ classList [ ( "between over", True ), ( "crowning", moment == Cheering && changesHands ) ] ]
                [ div [ class ("up-next " ++ ending.tint) ]
                    [ h1 [ class "winner", id "winner" ] [ text ending.title ]
                    , Maybe.map (crownNews room (moment == Cheering)) room.crowning |> Maybe.withDefault (text "")
                    , div [ class "over-bowl party" ] [ Bowl.view { level = 0.85, bubbles = 14, mostBubbles = 14, creatures = ending.creatures } ]
                    , div [ class "over-next" ] ending.next
                    ]
                , div [ class "between-side" ] (ending.scores Nothing :: after)
                ]
    in
    case moment of
        Counting passed ->
            div [ class "between over counting" ]
                [ div [ class "up-next team-wait" ]
                    [ h1 [] [ text "And the winner is" ]
                    , div [ class "over-bowl" ] [ Bowl.view { level = 0.85, bubbles = 14, mostBubbles = 14, creatures = [] } ]
                    ]
                , div [ class "between-side" ]
                    [ ending.scores (Just (round (toFloat ending.best * clamp 0 1 (toFloat passed / toFloat (countMs - 400))))) ]
                ]

        Cheering ->
            winner [ ending.story ]

        Revealing { place, named } ->
            case List.drop place room.awards of
                award :: _ ->
                    div [ class "between over" ]
                        [ reveal room named award
                        , div [ class "between-side" ] [ ending.scores Nothing, ending.story ]
                        ]

                [] ->
                    winner []

        Done ->
            -- Everybody has been looking at the story all through the titles.
            winner [ awards room, winsSoFar room, ending.story ]


{-| Where the crown goes. While everybody cheers, it leaves the old champ's head
here and lands on the winner's in the bowl.
-}
crownNews : RoomView -> Bool -> Crowning -> Html msg
crownNews room cheering crowning =
    p [ class "crown-news", id "crown-news" ]
        [ case ( cheering, crowning.from |> Maybe.andThen (\old -> Ui.findPerson room (Just old.id)) ) of
            ( True, Just old ) ->
                span [ class "loses-crown" ] [ Creature.wearing { emblem = old.emblem, hat = Just Hats.Crown } ]

            _ ->
                text ""
        , span [] [ text crowning.line ]
        ]


reveal : RoomView -> Bool -> Award -> Html FrontendMsg
reveal room named award =
    let
        person =
            Ui.findPerson room (Just award.player)

        tint =
            case ( named, person ) of
                ( True, Just winner ) ->
                    if room.things == Nothing then
                        Ui.teamClass room winner.team

                    else
                        "team-lagoon"

                _ ->
                    "team-wait"
    in
    div [ class ("up-next title-reveal " ++ tint), id "title-reveal", Attr.attribute "aria-live" "polite" ]
        [ Html.Keyed.node "div"
            [ class "title-stage" ]
            [ ( Titles.name award.title
              , div [ class "title-card" ]
                    [ div [ class "title-medal" ] [ Medal.view award.title ]
                    , h1 [] [ text (Titles.name award.title) ]
                    ]
              )
            ]
        , div [ class "title-holder" ]
            (case ( named, person ) of
                ( True, Just winner ) ->
                    [ div [ class "title-creature showing-off" ] [ Creature.wearing winner ]
                    , div []
                        [ p
                            [ classList
                                [ ( "title-name", True )

                                -- One long word can't wrap, so it has to shrink.
                                , ( "long", String.words winner.name |> List.any (\part -> String.length part > 8) )
                                ]
                            ]
                            [ text winner.name ]
                        , p [ class "title-deed" ] [ text (sentence (deed room award)) ]
                        ]
                    ]

                _ ->
                    [ p [ class "title-wait" ] [ text "goes to" ] ]
            )
        , button [ class "quiet", id "skip-titles", onClick PressedSkipTitles ] [ text "Show them all" ]
        ]


deed : RoomView -> Award -> String
deed room award =
    Titles.deed
        { count = award.count
        , other = Ui.findPerson room award.other |> Maybe.map .name |> Maybe.withDefault "somebody"
        , word = award.word
        }
        award.title


sentence : String -> String
sentence words =
    String.toUpper (String.left 1 words) ++ String.dropLeft 1 words


{-| Everybody's title, the best one first.
-}
awards : RoomView -> Html msg
awards room =
    let
        row award =
            case Ui.findPerson room (Just award.player) of
                Just person ->
                    div [ class "award" ]
                        [ div [ class "award-medal" ]
                            [ Medal.view award.title
                            , span [ class "award-creature" ] [ Creature.wearing person ]
                            ]
                        , div []
                            [ h3 [] [ text (Titles.name award.title) ]
                            , p [] [ text (person.name ++ " " ++ deed room award) ]
                            ]
                        ]

                Nothing ->
                    text ""
    in
    if List.isEmpty room.awards then
        text ""

    else
        div [ class "awards", id "awards" ] (List.reverse room.awards |> List.map row)


{-| Only the people who have won something, and only once there has been more
than one game, since before that it says what the winner's name already does.
-}
winsSoFar : RoomView -> Html msg
winsSoFar room =
    if room.wonBefore then
        div [ class "wins", id "wins" ]
            [ h2 [] [ text "Wins so far" ]
            , div [ class "wins-list" ]
                (List.filter (\person -> person.wins > 0) room.people
                    |> List.sortBy (\person -> ( -person.wins, person.id ))
                    |> List.map
                        (\person ->
                            span [ class "win" ]
                                [ Creature.wearing person
                                , text person.name
                                , span [ class "win-count" ] [ text (String.fromInt person.wins) ]
                                ]
                        )
                )
            ]

    else
        text ""
