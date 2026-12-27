module FamilyNight exposing (main, tests)

{-| Whole evenings of Fishbowl, played by several simulated phones at once.

Run `lamdera live` and open /tests/FamilyNight.elm to step through them visually.

-}

import Backend
import Dict
import Duration
import Effect.Browser.Dom as Dom
import Effect.Lamdera
import Effect.Test as T
import Effect.Time
import Expect
import Frontend
import Game
import Html
import Html.Attributes
import Json.Decode as Decode
import Json.Encode as Encode
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Test.Runner
import Things
import Types exposing (BackendModel, BackendMsg, FrontendModel, FrontendMsg, ToBackend, ToFrontend)
import Url


type alias Phone =
    T.FrontendActions ToBackend FrontendMsg FrontendModel ToFrontend BackendMsg BackendModel


type alias Step =
    T.Action ToBackend FrontendMsg FrontendModel ToFrontend BackendMsg BackendModel


type alias EndToEnd =
    T.EndToEndTest ToBackend FrontendMsg FrontendModel ToFrontend BackendMsg BackendModel


main : Program () (T.Model ToBackend FrontendMsg FrontendModel ToFrontend BackendMsg BackendModel) (T.Msg ToBackend FrontendMsg FrontendModel ToFrontend BackendMsg BackendModel)
main =
    T.viewer tests


config : T.Config ToBackend FrontendMsg FrontendModel ToFrontend BackendMsg BackendModel
config =
    { frontendApp = Frontend.app_
    , backendApp = Backend.app_
    , handleHttpRequest = always T.NetworkErrorResponse
    , handlePortToJs = always Nothing
    , handleFileUpload = always T.UnhandledFileUpload
    , handleMultipleFilesUpload = always T.UnhandledMultiFileUpload
    , domain = { protocol = Url.Https, host = "yarrcade.lamdera.app", port_ = Nothing, path = "", query = Nothing, fragment = Nothing }
    }


evening : String -> List Step -> EndToEnd
evening name =
    T.start name (Effect.Time.millisToPosix 1700000000000) config


{-| iPhone Duo, open, in landscape.
-}
duo : { width : Int, height : Int }
duo =
    { width = 951, height = 669 }


handheld : { width : Int, height : Int }
handheld =
    { width = 402, height = 874 }


laptop : { width : Int, height : Int }
laptop =
    { width = 1440, height = 900 }


{-| Open a moment with some options, go through this many steps, and look for
words on any of its phones. Then go through the rest of it, to see that every
step has something to do. None of it may touch the server.
-}
momentPlays : String -> String -> Int -> List String -> String -> EndToEnd
momentPlays slug options steps wanted lastStep =
    evening ("Key moment: " ++ slug ++ " " ++ options)
        [ opensPhone "dillon" ("/moments/" ++ slug ++ "?" ++ options) laptop <|
            \dillon ->
                [ has dillon "next-beat"
                , T.group (List.repeat steps (tap dillon "next-beat"))
                , T.group (List.map (sees dillon) wanted)
                , if lastStep == "" then
                    T.group []

                  else
                    sees dillon lastStep
                , T.checkState 0
                    (\data ->
                        if Dict.isEmpty data.backend.rooms then
                            Ok ()

                        else
                            Err "A key moment should not open a room"
                    )
                ]
        ]


opensPhone : String -> String -> { width : Int, height : Int } -> (Phone -> List Step) -> Step
opensPhone session path size =
    T.connectFrontend 100 (Effect.Lamdera.sessionIdFromString session) path size


tap : Phone -> String -> Step
tap phone id =
    phone.click 200 (Dom.id id)


{-| Pressing a form's button, or Go on the keyboard.
-}
submits : Phone -> String -> Step
submits phone form =
    phone.custom 200 (Dom.id form) "submit" (Encode.object [])


types : Phone -> String -> String -> Step
types phone id text =
    phone.input 100 (Dom.id id) text


sees : Phone -> String -> Step
sees phone text =
    phone.checkView 200 (Query.has [ Selector.text text ])


doesNotSee : Phone -> String -> Step
doesNotSee phone text =
    phone.checkView 200 (Query.hasNot [ Selector.text text ])


has : Phone -> String -> Step
has phone id =
    phone.checkView 200 (Query.has [ Selector.id id ])


hasNo : Phone -> String -> Step
hasNo phone id =
    phone.checkView 200 (Query.hasNot [ Selector.id id ])


reads : Phone -> String -> String -> Step
reads phone id text =
    phone.checkView 200 (Query.find [ Selector.id id ] >> Query.has [ Selector.text text ])


{-| Only one room exists in these tests, so its code is the shared link.
-}
withLink : (String -> List Step) -> Step
withLink steps =
    T.andThen 200
        (\data ->
            case Dict.keys data.backend.rooms of
                code :: _ ->
                    steps ("/" ++ code)

                [] ->
                    [ T.checkState 0 (\_ -> Err "No room was created") ]
        )


joins : Phone -> String -> List Step
joins phone name =
    [ types phone "name-input" name, submits phone "join-form" ]


writes : Phone -> Int -> List String -> List Step
writes phone player words =
    List.indexedMap (\i word -> types phone ("word-" ++ String.fromInt player ++ "-" ++ String.fromInt i) word) words
        ++ [ submits phone ("words-form-" ++ String.fromInt player) ]


{-| Dillon hosts on the Duo; Maya joins from the link. One word each, game
started, Dillon on Coral (up first) and Maya on Lagoon.
-}
gameNight : String -> (Phone -> Phone -> String -> List Step) -> EndToEnd
gameNight name steps =
    evening name
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , tap dillon "words-minus"
                , tap dillon "words-minus"
                , T.group (writes dillon 1 [ "Lighthouse" ])
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ T.group (joins maya "Maya")
                                , T.group (writes maya 2 [ "Karaoke" ])
                                , tap dillon "start-game"
                                , tap dillon "skip-recap"
                                , T.group (steps dillon maya link)
                                ]
                        ]
                    )
                ]
        ]


{-| A locked phone loses its connection and hears nothing until it wakes.
-}
fallsAsleep : String -> Phone -> Step
fallsAsleep session phone =
    T.backendUpdate 100 (Types.Disconnected (Effect.Lamdera.sessionIdFromString session) phone.clientId)


wakesUp : String -> Phone -> Step
wakesUp session phone =
    T.backendUpdate 100 (Types.Connected (Effect.Lamdera.sessionIdFromString session) phone.clientId)


wordBoxSays : Phone -> String -> Step
wordBoxSays maya text =
    maya.checkView 500 (Query.find [ Selector.id "word-2-0" ] >> Query.has [ Selector.attribute (valueIs text) ])


{-| Maya types a word but never drops it in. Dillon starts without her, and her
phone sleeps until he has started over with new words.
-}
sleepsThroughTheGame : String -> (Phone -> Phone -> List Step) -> EndToEnd
sleepsThroughTheGame name steps =
    evening name
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , tap dillon "words-minus"
                , tap dillon "words-minus"
                , T.group (writes dillon 1 [ "Lighthouse" ])
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ T.group (joins maya "Maya")
                                , types maya "word-2-0" "Karaoke"
                                , fallsAsleep "maya" maya
                                , tap dillon "start-game"
                                , tap dillon "confirm-yes"
                                , tap dillon "skip-recap"
                                , tap dillon "claim-clues"
                                , T.group (List.repeat 3 [ tap dillon "start-clock", tap dillon "got-it", tap dillon "got-it" ] |> List.concat)
                                , waits 3
                                , tap dillon "play-again"
                                , wakesUp "maya" maya
                                , has maya "words-form-2"
                                , T.group (steps dillon maya)
                                ]
                        ]
                    )
                ]
        ]


{-| Dillon hosts Things on the Duo, Maya has her own phone, and Sam shares his
with Grandma. Players are numbered in the order they join.
-}
thingsNight : String -> (Phone -> Phone -> Phone -> String -> List Step) -> EndToEnd
thingsNight name steps =
    evening name
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , tap dillon "mode-things"
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ opensPhone "sam" link handheld <|
                                    \sam ->
                                        [ T.group (joins maya "Maya")
                                        , hasNo dillon "start-game"
                                        , T.group (joins sam "Sam")
                                        , tap sam "add-person"
                                        , T.group (joins sam "Grandma")
                                        , tap dillon "start-game"
                                        , T.group (steps dillon maya sam link)
                                        ]
                                ]
                        ]
                    )
                ]
        ]


answers : Phone -> Int -> String -> Step
answers phone player text =
    T.group
        [ types phone ("answer-" ++ String.fromInt player) text
        , submits phone ("answer-form-" ++ String.fromInt player)
        ]


everyoneAnswers : Phone -> Phone -> Phone -> Step
everyoneAnswers dillon maya sam =
    T.group [ answers dillon 1 "Old string", answers maya 2 "Spare keys", answers sam 3 "Batteries", answers sam 4 "Coupons" ]


{-| Dillon hosts Deep Down on the Duo, and everybody has a phone. Dillon and Sam
are Coral, and Maya and Grandma are Lagoon.
-}
deepNight : String -> (Phone -> Phone -> Phone -> Phone -> String -> List Step) -> EndToEnd
deepNight name steps =
    evening name
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , tap dillon "mode-deep"
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ opensPhone "sam" link handheld <|
                                    \sam ->
                                        [ opensPhone "grandma" link handheld <|
                                            \grandma ->
                                                [ T.group (joins maya "Maya")
                                                , T.group (joins sam "Sam")
                                                , sees dillon "Needs 1 more person"
                                                , hasNo dillon "start-game"
                                                , T.group (joins grandma "Grandma")
                                                , sees maya "We're playing Deep Down"
                                                , T.group (steps dillon maya sam grandma link)
                                                ]
                                        ]
                                ]
                        ]
                    )
                ]
        ]


{-| Somebody hides on their own phone and says their clue out loud.
-}
hides : Phone -> Step
hides phone =
    T.group
        [ tap phone "claim-hiding"
        , sees phone "You're hiding here"
        , tap phone "said-it"
        ]


{-| How deep somebody is hiding, which no other phone knows yet.
-}
withSecret : (Int -> List Step) -> Step
withSecret steps =
    T.andThen 100
        (\data ->
            Dict.values data.backend.rooms
                |> List.concatMap
                    (\room ->
                        case room.phase of
                            Game.PlayingDeep game ->
                                steps game.state.at

                            _ ->
                                [ T.checkState 0 (\_ -> Err "Nobody is hiding") ]
                    )
        )


{-| Drag to a depth, the way a finger does, with the sea as tall as it is drawn.
-}
drags : Phone -> List Int -> Step
drags phone depths =
    let
        touch y =
            Encode.object
                [ ( "pageY", Encode.float (216 + 5 * toFloat y) )
                , ( "timeStamp", Encode.float (toFloat y * 1000) )
                , ( "currentTarget", Encode.object [ ( "offsetTop", Encode.float 0 ), ( "clientHeight", Encode.float 752 ) ] )
                ]
    in
    T.group
        (List.indexedMap
            (\i y ->
                phone.custom 60
                    (Dom.id "depth")
                    (if i == 0 then
                        "pointerdown"

                     else
                        "pointermove"
                    )
                    (touch y)
            )
            depths
            ++ [ phone.custom 60 (Dom.id "depth") "pointerup" (Encode.object []) ]
        )


{-| A card that has been signed, and maybe has a sticker from whoever guessed it.
-}
isCard : { words : String, owner : String, sticker : Maybe String } -> Phone -> Step
isCard { words, owner, sticker } phone =
    let
        card =
            Query.find [ Selector.class "sign", Selector.containing [ Selector.text words ] ]
    in
    phone.checkView 200
        (Expect.all
            [ card >> Query.find [ Selector.class "sign-name" ] >> Query.has [ Selector.text owner ]
            , case sticker of
                Just name ->
                    card >> Query.find [ Selector.class "seal" ] >> Query.has [ Selector.text name ]

                Nothing ->
                    card >> Query.hasNot [ Selector.class "seal" ]
            ]
        )


labelled : String -> Selector.Selector
labelled words =
    Selector.attribute (Html.Attributes.attribute "aria-label" words)


{-| The cards are shuffled, so find the one with this answer first.
-}
guessedRight : Phone -> String -> Step
guessedRight phone text =
    T.andThen 100
        (\data ->
            let
                card =
                    Dict.values data.backend.rooms
                        |> List.concatMap
                            (\room ->
                                case room.phase of
                                    Game.PlayingThings game ->
                                        case game.state.stage of
                                            Things.Reading reading ->
                                                List.filter (\answer -> answer.text == text) reading.answers

                                            _ ->
                                                []

                                    _ ->
                                        []
                            )
                        |> List.head
            in
            case card of
                Just answer ->
                    [ tap phone ("right-" ++ String.fromInt answer.id) ]

                Nothing ->
                    [ T.checkState 0 (\_ -> Err ("No answer says " ++ text)) ]
        )


seesNoWords : Phone -> Step
seesNoWords phone =
    T.group [ doesNotSee phone "Lighthouse", doesNotSee phone "Karaoke" ]


seesOneWord : Phone -> Step
seesOneWord phone =
    phone.checkView 200
        (Query.find [ Selector.id "word" ]
            >> Query.has [ Selector.containing [] ]
        )


inTheBowl : Phone -> List Int -> Step
inTheBowl phone creatures =
    phone.checkView 200
        (Query.find [ Selector.id "team-bowl" ]
            >> Expect.all (List.map (\i -> Query.has [ Selector.class ("cast-" ++ String.fromInt i) ]) creatures)
        )


notInTheBowl : Phone -> List Int -> Step
notInTheBowl phone creatures =
    phone.checkView 200
        (Query.find [ Selector.id "team-bowl" ]
            >> Expect.all (List.map (\i -> Query.hasNot [ Selector.class ("cast-" ++ String.fromInt i) ]) creatures)
        )


isPicked : Phone -> Int -> Bool -> Step
isPicked phone player picked =
    phone.checkView 200
        (Query.find [ Selector.id ("pick-" ++ String.fromInt player) ]
            >> Query.has
                [ Selector.attribute
                    (Html.Attributes.attribute "aria-pressed"
                        (if picked then
                            "true"

                         else
                            "false"
                        )
                    )
                ]
        )


{-| The team colour fills the whole screen and drains down it with the clock.
-}
waterIsFalling : Phone -> Step
waterIsFalling phone =
    phone.checkView 200
        (Expect.all
            [ Query.has [ Selector.id "water" ]
            , Query.hasNot [ Selector.id "water", Selector.style "transform" "translateY(0%)" ]
            ]
        )


{-| Let time pass with every timer firing. (`fastForward` skips timers, so it is
only right while no clock is running.)
-}
waits : Float -> Step
waits seconds =
    T.checkState (seconds * 1000) (\_ -> Ok ())


{-| What a phone shows should match the server's clock, give or take one redraw.
-}
showsTheRightTime : Phone -> Step
showsTheRightTime phone =
    T.andThen 0
        (\data ->
            case Dict.values data.backend.rooms |> List.filterMap clockEnd of
                end :: _ ->
                    let
                        left =
                            end - Effect.Time.posixToMillis data.time

                        rounded ms =
                            String.fromInt (ceiling (toFloat ms / 1000))
                    in
                    [ phone.checkView 0
                        (\html ->
                            if List.any (\ms -> passes (Query.find [ Selector.id "seconds" ] >> Query.has [ Selector.exactText (rounded ms) ]) html) [ left, left + 150 ] then
                                Expect.pass

                            else
                                Expect.fail ("The clock should say " ++ rounded left)
                        )
                    ]

                [] ->
                    [ T.checkState 0 (\_ -> Err "No clock is running") ]
        )


passes : (a -> Expect.Expectation) -> a -> Bool
passes check value =
    Test.Runner.getFailureReason (check value) == Nothing


clockEnd : Game.Room -> Maybe Int
clockEnd room =
    case room.phase of
        Game.Playing game ->
            case game.stage of
                Game.Guessing turn ->
                    case turn.clock of
                        Game.Running end ->
                            Just end

                        Game.Paused _ ->
                            Nothing

                _ ->
                    Nothing

        _ ->
            Nothing


{-| How many times a phone has played this sound.
-}
hasPlayed : Phone -> String -> Int -> Step
hasPlayed phone sound times =
    T.checkState 0
        (\data ->
            let
                played =
                    List.filter
                        (\request ->
                            (request.clientId == phone.clientId)
                                && (Decode.decodeValue (Decode.field "name" Decode.string) request.value == Ok sound)
                        )
                        data.portRequests
                        |> List.length
            in
            if played == times then
                Ok ()

            else
                Err ("Expected " ++ sound ++ " " ++ String.fromInt times ++ " times, but it played " ++ String.fromInt played ++ " times")
        )


tests : List EndToEnd
tests =
    [ evening "The front door says Yarrcade"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ sees dillon "Yarrcade"
                , sees dillon "Party games for everyone in the room."
                , has dillon "create-room"
                ]
        ]
    , evening "The lobby: joining, writing words, and the nudge for stragglers"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , has dillon "name-input"
                , T.group (joins dillon "Dillon")
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ T.group (joins maya "Maya")
                                , sees dillon "Maya"
                                , T.group (writes dillon 1 [ "Lighthouse", "Moonwalk", "Grandpa's truck" ])
                                , sees dillon "Waiting for Maya"
                                , sees maya "You're the last one"
                                , doesNotSee maya "Lighthouse"
                                , T.group (writes maya 2 [ "Karaoke", "Snorkel", "Tax return" ])
                                , sees dillon "Everyone's words are in"
                                , sees maya "Everyone's words are in"
                                , sees maya "Put your phone away"
                                , doesNotSee dillon "Put your phone away"
                                , tap maya "unfinalize-2"
                                , sees dillon "Waiting for Maya"
                                , types maya "word-2-0" "Karaoke night"
                                , submits maya "words-form-2"
                                , sees dillon "Everyone's words are in"
                                , hasNo maya "start-game"
                                , tap dillon "start-game"
                                , sees maya "Round 1"
                                ]
                        ]
                    )
                ]
        ]
    , evening "The lobby: people arrive with a splash, name their team and show off"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , reads dillon "entrance" "Dillon"
                , waits 3
                , hasNo dillon "entrance"
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ tap maya "creature-9"
                                , sees maya "Undefeated since Tuesday"
                                , T.group (joins maya "Maya")
                                , reads dillon "entrance" "Maya"
                                , reads dillon "entrance" "Undefeated since Tuesday"
                                , hasNo maya "entrance"
                                , hasNo maya "rename-0"
                                , tap maya "rename-1"
                                , types maya "team-name-1" "Soggy Biscuits"
                                , submits maya "team-form-1"
                                , sees dillon "Soggy Biscuits"
                                , hasNo dillon "show-off-2"
                                , waits 3
                                , dillon.checkView 200 (Query.findAll [ Selector.class "showing-off" ] >> Query.count (Expect.equal 0))
                                , tap maya "show-off-2"
                                , dillon.checkView 200 (Query.findAll [ Selector.class "showing-off" ] >> Query.count (Expect.equal 1))
                                , has dillon "mute"
                                , hasNo maya "mute"
                                ]
                        ]
                    )
                ]
        ]
    , evening "Words can't be finalized until they're all written, and survive a refresh"
        [ opensPhone "maya" "/" handheld <|
            \maya ->
                [ tap maya "create-room"
                , T.group (joins maya "Maya")
                , types maya "word-1-0" "Karaoke"
                , maya.checkView 100 (Query.find [ Selector.id "finalize-1" ] >> Query.has [ Selector.disabled True ])
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \refreshed ->
                                [ refreshed.checkView 200 (Query.find [ Selector.id "word-1-0" ] >> Query.has [ Selector.attribute (valueIs "Karaoke") ]) ]
                        ]
                    )
                ]
        ]
    , evening "While a team is guessing, all of them swim in the bowl on the display"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , tap dillon "creature-8"
                , T.group (joins dillon "Dillon")
                , tap dillon "words-minus"
                , tap dillon "words-minus"
                , T.group (writes dillon 1 [ "Lighthouse" ])
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ tap maya "creature-2"
                                , T.group (joins maya "Maya")
                                , T.group (writes maya 2 [ "Karaoke" ])
                                , opensPhone "sam" link handheld <|
                                    \sam ->
                                        [ tap sam "creature-9"
                                        , T.group (joins sam "Sam")
                                        , T.group (writes sam 3 [ "Snorkel" ])
                                        , tap dillon "start-game"
                                        , tap sam "claim-clues"
                                        , tap sam "start-clock"
                                        , inTheBowl dillon [ 8, 9 ]
                                        , notInTheBowl dillon [ 2 ]
                                        ]
                                ]
                        ]
                    )
                ]
        ]
    , evening "The creature page shows everyone, and tapping one puts it in the bowl"
        [ opensPhone "dillon" "/creatures" duo <|
            \dillon ->
                [ sees dillon "Meet the regulars"
                , T.group (List.map (\i -> has dillon ("show-" ++ String.fromInt i)) (List.range 0 19))
                , sees dillon "Humuhumu"
                , sees dillon "Monk seal"
                , sees dillon "Walrus"
                , sees dillon "Parrotfish"
                , notInTheBowl dillon [ 14 ]
                , tap dillon "show-14"
                , inTheBowl dillon [ 14 ]
                , tap dillon "show-19"
                , inTheBowl dillon [ 19 ]
                , T.checkState 0
                    (\data ->
                        if Dict.isEmpty data.backend.rooms then
                            Ok ()

                        else
                            Err "Looking at the creatures should not open a room"
                    )
                ]
        ]
    , momentPlays "pulls-ahead" "" 3 [ "Coral takes the lead" ] "The boats land"
    , momentPlays "pulls-ahead" "was-first=0&was-second=9&words=2" 3 [ "Coral closes in", "7 behind Lagoon" ] "The boats land"
    , momentPlays "steal-a-hat" "" 4 [ "Sam took Maya's" ] "Sam steals"
    , momentPlays "first-word" "words=endless" 2 [ "Got it" ] "Dillon sees the first word"
    , momentPlays "first-word" "" 7 [ "Time" ] ""
    , momentPlays "dare" "went=slipped&points=3" 6 [ "Dillon slipped", "3 points to Lagoon" ] ""
    , momentPlays "empties-bowl" "" 2 [ "You emptied the bowl!", "Dillon keeps going" ] ""
    , momentPlays "who-wrote-it" "" 3 [ "wrote it" ] ""
    , momentPlays "found-them" "off-by=0" 7 [ "4 points" ] ""
    , momentPlays "titles" "title=evil-genius&count=42&word=long" 3 [ "Evil genius", "42 seconds in all" ] ""
    , momentPlays "who-wrote-it" "people=8" 6 [ "Next round" ] ""
    , momentPlays "titles" "game=things" 2 [ "Maya wins" ] ""
    , momentPlays "titles" "game=things&went=tie" 2 [ "Dillon and Maya tie" ] ""
    , momentPlays "titles" "game=things&went=comeback&people=3" 2 [ "Dillon wins" ] ""
    , momentPlays "titles" "game=things&went=runaway&people=8" 2 [ "Maya wins" ] ""
    , momentPlays "titles" "game=deep-down&went=tie" 1 [] ""
    , momentPlays "titles" "went=tie&teams=4&people=8" 2 [ "It's a tie" ] ""
    , evening "A phone in a key moment really works, and doing the next step by hand moves the script along"
        [ opensPhone "dillon" "/moments/first-word?beat=1" laptop <|
            \dillon ->
                [ tap dillon "start-clock"
                , has dillon "got-it"
                , dillon.checkView 100 (Query.find [ Selector.id "beat-2" ] >> Query.has [ Selector.attribute (Html.Attributes.attribute "aria-current" "step") ])
                , doesNotSee dillon "off the script"
                , tap dillon "pause"
                , sees dillon "off the script"
                , tap dillon "restart"
                , doesNotSee dillon "off the script"
                ]
        ]
    , evening "A title that was asked for stays up until the next step"
        [ opensPhone "dillon" "/moments/titles?beat=3&title=evil-genius&count=42" laptop <|
            \dillon ->
                [ waits 12
                , sees dillon "42 seconds in all"
                ]
        ]
    , evening "A key moment plays by itself, and freezes"
        [ opensPhone "dillon" "/moments/first-word" laptop <|
            \dillon ->
                [ tap dillon "autoplay"
                , waits 9
                , has dillon "got-it"
                , tap dillon "freeze"
                , tap dillon "restart"
                , waits 9
                , hasNo dillon "got-it"
                ]
        ]
    , evening "Everyone picks a different sea creature"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , tap dillon "creature-8"
                , T.group (joins dillon "Dillon")
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ maya.checkView 100 (Query.find [ Selector.id "creature-8" ] >> Query.has [ Selector.disabled True ])
                                , tap maya "creature-2"
                                , T.group (joins maya "Maya")
                                , T.checkBackend 100
                                    (\backend ->
                                        case Dict.values backend.rooms |> List.concatMap (.players >> Dict.values) |> List.map .emblem of
                                            [ 8, 2 ] ->
                                                Ok ()

                                            other ->
                                                Err ("Creatures were " ++ Debug.toString other)
                                    )
                                ]
                        ]
                    )
                ]
        ]
    , evening "Finishing your words lets you steal a hat, and the victim has to finish to get it back"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , tap dillon "creature-12"
                , T.group (joins dillon "Dillon")
                , tap dillon "words-minus"
                , tap dillon "words-minus"
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ tap maya "creature-2"
                                , T.group (joins maya "Maya")
                                , hasNo maya "steal-1"
                                , T.group (writes maya 2 [ "Karaoke" ])
                                , tap maya "steal-1"
                                , reads maya "theft" "You took Dillon's captain's cap"
                                , reads dillon "robbed-1" "Maya took your captain's cap"
                                , hasNo dillon "theft"
                                , hasNo dillon "steal-2"
                                , T.group (writes dillon 1 [ "Lighthouse" ])
                                , tap dillon "steal-2"
                                , reads dillon "theft" "Dillon took Maya's captain's cap"
                                , reads maya "robbed-2" "Dillon took your captain's cap"
                                , tap dillon "start-game"
                                , hasNo maya "steal-1"
                                ]
                        ]
                    )
                ]
        ]
    , evening "Two people can share one phone to write their words"
        [ opensPhone "maya" "/" handheld <|
            \maya ->
                [ tap maya "create-room"
                , T.group (joins maya "Maya")
                , T.group (writes maya 1 [ "Karaoke", "Snorkel", "Tax return" ])
                , tap maya "add-person"
                , T.group (joins maya "Nana")
                , doesNotSee maya "Karaoke"
                , T.group (writes maya 2 [ "Bingo", "Knitting", "Elvis" ])
                , sees maya "Everyone's words are in"
                ]
        ]
    , evening "A mistyped code explains itself"
        [ opensPhone "lost" "/ZZZZ" handheld <|
            \lost ->
                [ sees lost "ZZZZ"
                , has lost "create-room"
                ]
        ]
    , gameNight "A whole game: three rounds with the same words, then play again"
        (\dillon maya _ ->
            [ sees dillon "Coral"
            , has dillon "scores"
            , tap maya "claim-clues"
            , seesNoWords maya
            , tap maya "start-clock"
            , seesOneWord maya
            , seesNoWords dillon
            , hasNo dillon "scores"
            , hasNo maya "scores"
            , reads dillon "words-left" "2"
            , tap maya "got-it"
            , reads dillon "words-left" "1"
            , tap maya "got-it"
            , sees maya "Round 2"
            , seesNoWords maya
            , tap maya "start-clock"
            , seesOneWord maya
            , tap maya "got-it"
            , tap maya "got-it"
            , sees maya "Round 3"
            , tap maya "start-clock"
            , tap maya "got-it"
            , tap maya "got-it"
            , has dillon "scores"
            , doesNotSee dillon "Coral wins"
            , sees dillon "And the winner is"
            , waits 3
            , sees dillon "Coral wins"
            , sees maya "Coral wins"
            , has dillon "graph"
            , has maya "graph"
            , hasNo maya "play-again"
            , tap dillon "play-again"
            , has dillon "word-1-0"
            , has maya "word-2-0"
            ]
        )
    , gameNight "After a turn the shared screen shows the race, then who's up, and phones don't give it away"
        (\dillon maya _ ->
            [ tap maya "claim-clues"
            , tap maya "start-clock"
            , waits 1
            , tap maya "got-it"
            , waits 61
            , reads dillon "recap-headline" "Dillon got"
            , hasNo dillon "scores"
            , hasNo maya "scores"
            , has maya "look-up"

            -- Nothing holds up whoever wants to get going.
            , has maya "claim-clues"
            , waits 2
            , reads dillon "recap-headline" "Coral takes the lead"
            , reads dillon "recap-detail" "1 ahead of Lagoon"
            , reads dillon "recap-total-0" "1"
            , hasPlayed dillon "takesTheLead" 1
            , hasPlayed maya "takesTheLead" 0
            , waits 3
            , reads dillon "walk-up" "Maya"
            , reads dillon "walk-up-fact" "First turn. No mistakes so far"
            , reads dillon "walk-up-stakes" "Lagoon: 1 behind Coral"
            , has maya "scores"
            , waits 5
            , hasNo dillon "recap"
            , has dillon "scores"
            , reads dillon "total-0" "1"
            ]
        )
    , gameNight "Starting the next turn cuts the show short"
        (\dillon maya _ ->
            [ tap maya "claim-clues"
            , tap maya "start-clock"
            , waits 62
            , has dillon "recap"
            , tap maya "claim-clues"
            , hasNo dillon "recap"
            , tap maya "start-clock"
            , has dillon "seconds"
            , seesOneWord maya
            ]
        )
    , gameNight "A dare: Lagoon names it, Dillon takes it, and the room decides"
        (\dillon maya _ ->
            [ has maya "dare-0"
            , tap maya "dare-0"
            , reads dillon "dare" "Lagoon dares Dillon"
            , tap maya "dare-points-3"
            , tap dillon "claim-clues"
            , reads dillon "take-dare" "3 points"
            , has maya "dare"
            , hasNo maya "dare-0"
            , tap dillon "take-dare"
            , seesOneWord dillon
            , has dillon "dare-in-play"
            , has maya "dare-in-play"
            , tap dillon "got-it"
            , waits 62
            , reads maya "judge" "Did Dillon do it?"
            , waits 8
            , reads maya "total-0" "1"

            -- Nobody walks up until it's settled.
            , hasNo dillon "recap"
            , reads dillon "judge" "Did Dillon do it?"
            , tap maya "dare-broken"
            , reads dillon "recap-headline" "Dillon slipped"
            , reads dillon "recap-detail" "3 points to Lagoon"
            , waits 5
            , reads dillon "recap-headline" "Lagoon takes the lead"
            , waits 4
            , reads dillon "walk-up" "Maya"
            , tap dillon "skip-recap"
            , reads dillon "total-1" "3"
            , reads dillon "dare-result" "Dillon slipped"
            , hasNo dillon "judge"
            ]
        )
    , gameNight "A dare on the last turn is settled before the winner is announced"
        (\dillon maya _ ->
            [ tap dillon "host-button"
            , tap dillon "tab-game"
            , tap dillon "next-round"
            , tap dillon "next-round"
            , tap maya "dare-0"
            , tap maya "claim-clues"
            , tap maya "take-dare"
            , tap maya "got-it"
            , tap maya "got-it"
            , doesNotSee dillon "And the winner is"
            , tap dillon "skip-recap"
            , reads dillon "judge" "Did Dillon do it?"
            , tap dillon "dare-kept"
            , sees dillon "And the winner is"
            , waits 3
            , sees dillon "Coral wins"
            ]
        )
    , gameNight "When time runs out the word disappears and the other team is up"
        (\dillon maya _ ->
            [ tap maya "claim-clues"
            , tap maya "start-clock"
            , seesOneWord maya
            , waits 58
            , seesOneWord maya
            , maya.checkView 2500 (Query.hasNot [ Selector.id "word" ])
            , tap dillon "skip-recap"
            , has dillon "scores"
            , reads dillon "up-next" "Lagoon"
            , has maya "claim-clues"
            ]
        )
    , gameNight "A crying baby: pause, come back later, add time"
        (\dillon maya _ ->
            [ tap maya "claim-clues"
            , tap maya "start-clock"
            , waits 20
            , tap dillon "host-button"
            , tap dillon "host-pause"
            , seesNoWords maya
            , sees maya "Paused"
            , sees dillon "Paused"
            , sees dillon "words left"
            , T.fastForward (Duration.minutes 10)
            , sees maya "Paused"
            , tap dillon "time-plus"
            , tap dillon "host-resume"
            , seesOneWord maya
            , waits 45
            , seesOneWord maya
            ]
        )
    , gameNight "The clue phone dies: the host carries on from their own"
        (\dillon maya _ ->
            [ tap maya "claim-clues"
            , tap maya "start-clock"
            , seesOneWord maya
            , tap dillon "host-button"
            , tap dillon "take-clues"
            , seesOneWord dillon
            , seesNoWords maya
            , tap dillon "got-it"
            , reads maya "words-left" "1"
            ]
        )
    , gameNight "The clue phone reloads mid-turn and picks up where it was"
        (\_ maya link ->
            [ tap maya "claim-clues"
            , tap maya "start-clock"
            , opensPhone "maya" link handheld (\reloaded -> [ seesOneWord reloaded, tap reloaded "got-it", reads maya "words-left" "1" ])
            ]
        )
    , gameNight "Who's up can be seen and changed before anybody starts"
        (\dillon maya link ->
            [ opensPhone "sam" link handheld <|
                \sam ->
                    [ T.group (joins sam "Sam")
                    , reads dillon "up-name" "Dillon is up"
                    , isPicked sam 1 True
                    , isPicked sam 3 False
                    , hasNo sam "pick-2"

                    -- The words belong on the phone of whoever is up.
                    , reads dillon "claim-clues" "Start my turn"
                    , reads sam "start-where" "Dillon"
                    , tap sam "pick-3"
                    , T.group (List.map (\phone -> reads phone "up-name" "Sam is up") [ dillon, maya, sam ])
                    , isPicked dillon 3 True
                    , reads sam "claim-clues" "Start my turn"
                    , reads dillon "start-where" "Sam"
                    , tap sam "claim-clues"
                    , reads dillon "up-name" "Sam"
                    , tap sam "start-clock"
                    , seesOneWord sam
                    , seesNoWords dillon
                    ]
            ]
        )
    , gameNight "The display counts the words a team is getting"
        (\dillon maya _ ->
            [ tap dillon "claim-clues"
            , tap dillon "start-clock"
            , reads maya "words-guessed" "0"
            , tap dillon "got-it"
            , reads maya "words-guessed" "1"
            , reads maya "words-left" "1"
            ]
        )
    , gameNight "Creatures can show off from the side while the other team guesses"
        (\dillon maya link ->
            [ opensPhone "tablet" link duo <|
                \tablet ->
                    [ tap tablet "watch"
                    , has dillon "my-creature-1"
                    , has maya "my-creature-2"
                    , tap dillon "claim-clues"
                    , tap dillon "start-clock"
                    , hasNo dillon "my-creature-1"
                    , tap maya "my-creature-2"
                    , reads tablet "audience" "Maya"

                    -- Nothing gets between the clue giver and the word.
                    , hasNo dillon "audience"
                    , waits 3
                    , doesNotSee tablet "Maya"
                    ]
            ]
        )
    , gameNight "Skipping, and taking back a mistaken tap"
        (\dillon maya _ ->
            [ tap maya "claim-clues"
            , tap maya "start-clock"
            , tap maya "skip"
            , reads dillon "words-left" "2"
            , tap maya "got-it"
            , reads dillon "words-left" "1"
            , tap maya "undo-guess"
            , reads dillon "words-left" "2"
            , seesOneWord maya
            ]
        )
    , gameNight "Fixing the score, undoing, and reopening a turn"
        (\dillon maya _ ->
            [ tap maya "claim-clues"
            , tap maya "start-clock"
            , waits 60
            , waits 2
            , tap dillon "skip-recap"
            , reads dillon "total-0" "0"
            , tap dillon "host-button"
            , tap dillon "points-plus-0"
            , reads dillon "total-0" "1"
            , tap dillon "points-minus-0"
            , reads dillon "total-0" "0"
            , tap dillon "reopen-turn"
            , sees maya "Paused"
            , tap dillon "host-resume"
            , seesOneWord maya
            , tap maya "got-it"
            , tap dillon "end-turn"
            , tap dillon "skip-recap"
            , reads dillon "total-0" "1"
            , tap dillon "undo"
            , sees maya "Paused"
            ]
        )
    , evening "The host's phone dies in the lobby and someone else takes over"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ T.group (joins maya "Maya")
                                , hasNo maya "become-host"
                                , T.backendUpdate 100 (Types.Disconnected (Effect.Lamdera.sessionIdFromString "dillon") dillon.clientId)
                                , tap maya "become-host"
                                , has maya "host-button"
                                ]
                        ]
                    )
                ]
        ]
    , gameNight "A phone that never joined can still be the big display"
        (\_ maya link ->
            [ opensPhone "tablet" link duo <|
                \tablet ->
                    [ tap tablet "watch"
                    , has tablet "scores"
                    , tap maya "claim-clues"
                    , tap maya "start-clock"
                    , waits 2
                    , T.group (List.map waterIsFalling [ tablet, maya ])
                    , reads tablet "seconds" "5"
                    , reads tablet "words-left" "2"
                    , seesNoWords tablet
                    ]
            ]
        )
    , gameNight "A laptop takes the show over from the host's phone, and gives it back when it drops"
        (\dillon maya link ->
            [ has dillon "mute"
            , opensPhone "laptop" link laptop <|
                \tv ->
                    [ has dillon "mute"
                    , tap tv "watch"
                    , has tv "mute"
                    , hasNo dillon "mute"
                    , tap maya "claim-clues"
                    , tap maya "start-clock"
                    , waits 1
                    , tap maya "got-it"
                    , waits 61
                    , reads tv "recap-headline" "Dillon got"
                    , hasNo dillon "recap"
                    , has dillon "look-up"
                    , waits 2
                    , hasPlayed tv "pop" 1
                    , hasPlayed tv "tick" 5
                    , hasPlayed tv "takesTheLead" 1
                    , hasPlayed dillon "pop" 0
                    , hasPlayed dillon "tick" 0
                    , hasPlayed dillon "takesTheLead" 0

                    -- Somebody closes the laptop in the middle of the show.
                    , fallsAsleep "laptop" tv
                    , has dillon "recap"
                    , has dillon "mute"
                    , waits 10
                    , tap maya "claim-clues"
                    , tap maya "start-clock"
                    , tap maya "got-it"
                    , waits 1
                    , hasPlayed dillon "splash" 1
                    , hasPlayed tv "splash" 0

                    -- And opens it again.
                    , wakesUp "laptop" tv
                    , hasNo dillon "mute"
                    , has tv "mute"
                    ]
            ]
        )
    , gameNight "A refreshed shared screen goes straight back to its room"
        (\dillon maya link ->
            [ opensPhone "laptop" link laptop <|
                \tv ->
                    [ tap tv "watch"
                    , has tv "scores"
                    , fallsAsleep "laptop" tv
                    , has dillon "mute"
                    , opensPhone "laptop" (link ++ "?screen") laptop <|
                        \refreshed ->
                            [ hasNo refreshed "join-form"
                            , has refreshed "scores"
                            , hasNo dillon "mute"

                            -- The browser won't let it make a sound until it's touched.
                            , reads refreshed "mute" "Sound is off"
                            , tap refreshed "mute"
                            , doesNotSee refreshed "Sound is off"
                            , tap maya "claim-clues"
                            , tap maya "start-clock"
                            , reads refreshed "words-left" "2"
                            , seesNoWords refreshed
                            , tap maya "got-it"
                            , waits 1

                            -- One for turning the sound on, and one for the word.
                            , hasPlayed refreshed "pop" 2
                            , hasPlayed dillon "pop" 0
                            ]
                    ]
            ]
        )
    , gameNight "With two shared screens, the host's phone waits for the last one to drop"
        (\dillon _ link ->
            [ opensPhone "laptop" link laptop <|
                \tv ->
                    [ tap tv "watch"
                    , opensPhone "tablet" link duo <|
                        \tablet ->
                            [ tap tablet "watch"
                            , fallsAsleep "laptop" tv
                            , hasNo dillon "mute"
                            , fallsAsleep "tablet" tablet
                            , has dillon "mute"
                            ]
                    ]
            ]
        )
    , evening "When somebody starts playing on the shared screen, the host's phone takes over"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , withLink
                    (\link ->
                        [ opensPhone "laptop" link laptop <|
                            \tv ->
                                [ tap tv "watch"
                                , hasNo dillon "mute"
                                , opensPhone "maya" link handheld <|
                                    \maya ->
                                        [ T.group (joins maya "Maya")
                                        , reads tv "entrance" "Maya"
                                        , hasNo dillon "entrance"
                                        ]
                                , tap tv "add-person"
                                , has dillon "mute"
                                , T.group (joins tv "Grandpa")
                                , reads dillon "entrance" "Grandpa"
                                , hasNo tv "entrance"
                                ]
                        ]
                    )
                ]
        ]
    , gameNight "A phone with nothing to do goes dark while a shared screen has the clock, and never without one"
        (\dillon maya link ->
            [ opensPhone "sam" link handheld <|
                \sam ->
                    [ T.group (joins sam "Sam")
                    , tap dillon "claim-clues"
                    , tap dillon "start-clock"

                    -- The host's phone might be in somebody's hand, so it doesn't count.
                    , has sam "seconds"
                    , hasNo sam "lights-out"
                    , opensPhone "tablet" link duo <|
                        \tablet ->
                            [ tap tablet "watch"
                            , reads sam "lights-out" "Watch Dillon"
                            , hasNo sam "seconds"
                            , hasNo sam "words-left"
                            , has tablet "seconds"
                            , reads maya "lights-out" "Not your turn"
                            , seesOneWord dillon

                            -- Somebody showing off is for the shared screen.
                            , tap maya "my-creature-2"
                            , has tablet "audience"
                            , hasNo sam "audience"

                            -- The phones are all there is again.
                            , fallsAsleep "tablet" tablet
                            , has sam "seconds"
                            , wakesUp "tablet" tablet
                            , has sam "lights-out"
                            , tap sam "show-here"
                            , has sam "seconds"
                            , tap dillon "got-it"
                            , reads sam "words-guessed" "1"

                            -- Between turns every phone has something to do.
                            , tap dillon "host-button"
                            , tap dillon "end-turn"
                            , hasNo sam "lights-out"
                            ]
                    ]
            ]
        )
    , thingsNight "Things: phones go dark for the guessing while a shared screen shows it, but not the judge's"
        (\dillon maya sam link ->
            [ tap maya "claim-judge"
            , tap maya "prompt-0"
            , everyoneAnswers dillon maya sam
            , tap maya "start-reading"
            , has sam "turn-now"
            , opensPhone "tablet" link duo <|
                \tablet ->
                    [ tap tablet "watch"
                    , reads sam "lights-out" "Listen to Maya"

                    -- The host has nothing to do either, but can always step in.
                    , has dillon "lights-out"
                    , has dillon "host-button"
                    , reads sam "lights-out" "own up"
                    , hasNo sam "turn-now"
                    , has maya "answers"
                    , guessedRight maya "Old string"
                    , has tablet "reveal"
                    , hasNo sam "reveal"
                    , has sam "lights-out"

                    -- The next prompt needs every phone again.
                    , tap maya "next-prompt"
                    , tap maya "confirm-yes"
                    , hasNo sam "lights-out"
                    , has sam "next-judge"
                    ]
            ]
        )
    , thingsNight "Things: a dark phone still says that an answer was left out"
        (\dillon maya sam link ->
            [ opensPhone "tablet" link duo <|
                \tablet ->
                    [ tap tablet "watch"
                    , tap dillon "claim-judge"
                    , tap dillon "prompt-0"
                    , answers dillon 1 "Old string"
                    , T.group [ answers sam 3 "Batteries", answers sam 4 "Coupons" ]
                    , types maya "answer-2" "Spare k"
                    , tap dillon "read-early"
                    , tap dillon "confirm-yes"
                    , reads maya "lights-out" "They started without Maya's answer"
                    ]
            ]
        )
    , evening "The creature you picked stays put while you join, and the next person starts fresh"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , tap dillon "creature-9"
                , types dillon "name-input" "Dillon"
                , dillon.custom 200 (Dom.id "join-form") "submit" (Encode.object [])

                -- The server hasn't answered yet.
                , dillon.checkView 0
                    (Expect.all
                        [ Query.has [ Selector.id "join-form" ]
                        , Query.find [ Selector.id "creature-9" ] >> Query.has [ Selector.class "chosen" ]
                        , Query.has [ Selector.id "name-input", Selector.attribute (valueIs "Dillon") ]
                        ]
                    )
                , sees dillon "write 3 words"
                , T.group (writes dillon 1 [ "Kite", "Moon", "Toast" ])
                , tap dillon "add-person"
                , dillon.checkView 200
                    (Expect.all
                        [ Query.has [ Selector.id "name-input", Selector.attribute (valueIs "") ]
                        , Query.find [ Selector.id "creature-14" ] >> Query.has [ Selector.class "chosen" ]
                        ]
                    )
                ]
        ]
    , sleepsThroughTheGame "Words never dropped in are gone when a phone wakes up in the next game"
        (\_ maya -> [ wordBoxSays maya "" ])
    , sleepsThroughTheGame "After sleeping through a game, the button waits for new words and then works"
        (\dillon maya ->
            [ maya.checkView 200 (Query.find [ Selector.id "finalize-2" ] >> Query.has [ Selector.disabled True ])
            , T.group (writes maya 2 [ "Snorkel" ])
            , sees maya "Maya's words are in the bowl"
            , sees dillon "Waiting for Dillon"
            ]
        )
    , evening "Words typed so far survive a dropped connection in the lobby"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ T.group (joins maya "Maya")
                                , types maya "word-2-0" "Karaoke"
                                , fallsAsleep "maya" maya
                                , tap dillon "shuffle-teams"
                                , wakesUp "maya" maya
                                , wordBoxSays maya "Karaoke"
                                ]
                        ]
                    )
                ]
        ]
    , thingsNight "Things: a whole game, from prompt to winner"
        (\dillon maya sam _ ->
            [ sees maya "Dillon is the judge"
            , sees dillon "Dillon, you're the judge"
            , tap maya "claim-judge"
            , sees dillon "Maya is picking a prompt"
            , types maya "own-prompt" "Things in the junk drawer"
            , submits maya "own-prompt-form"
            , sees dillon "Things in the junk drawer"
            , sees sam "Sam's answer"
            , answers dillon 1 "Old string"
            , sees dillon "Waiting for Maya, Sam and 1 more"
            , answers sam 3 "Batteries"
            , sees sam "Pass the phone to Grandma"
            , doesNotSee sam "Batteries"
            , answers sam 4 "Coupons"
            , hasNo sam "start-reading"
            , answers maya 2 "Spare keys"
            , sees dillon "Every answer is in"
            , tap maya "start-reading"
            , T.group (List.map (sees maya) [ "Old string", "Spare keys", "Batteries", "Coupons" ])
            , T.group (List.map (doesNotSee dillon) [ "Old string", "Spare keys", "Batteries", "Coupons" ])
            , T.group (List.map (doesNotSee sam) [ "Old string", "Spare keys", "Batteries", "Coupons" ])

            -- Maya has to read them all first, and guessing is out loud.
            , sees dillon "Sam guesses first"
            , reads dillon "what-to-do" "First, Maya reads every answer out loud. Then Sam says who wrote one."
            , reads dillon "next-up" "Grandma is next"
            , sees sam "Sam, you guess first"
            , sees maya "Read every answer out loud. Then Sam guesses out loud who wrote one."
            , reads maya "turn-bar" "Sam is up"
            , reads maya "turn-bar" "Grandma is next"
            , sees maya "Nobody can guess yours"
            , hasNo maya "take-back"

            -- The one guessing and everybody else are told different things.
            , reads sam "what-to-do" "Then say who wrote one."
            , doesNotSee dillon "Then say who wrote one"

            -- Somebody peeking at the judge's phone can't tell which one is Maya's.
            , maya.checkView 200 (Query.findAll [ Selector.class "verdict-right" ] >> Query.count (Expect.equal 4))
            , guessedRight maya "Spare keys"
            , reads maya "slip" "That one's yours"
            , maya.checkView 200 (Query.findAll [ Selector.class "verdict-right" ] >> Query.count (Expect.equal 4))
            , reads dillon "points-3" "0"
            , sees dillon "Sam guesses first"
            , tap maya "wrong-guess"
            , sees dillon "Grandma is guessing"
            , reads dillon "what-to-do" "Grandma says out loud who wrote what. If it's yours, own up, and Maya marks it."
            , reads dillon "next-up" "Dillon is next"
            , sees maya "Grandma guesses out loud. When the writer owns up, tap the check on their answer."
            , maya.checkView 200 (Query.find [ Selector.id "open-answers" ] >> Query.has [ labelled "Grandma got this right" ])
            , reads maya "wrong-guess" "Next turn"
            , maya.checkView 200 (Query.find [ Selector.id "wrong-guess" ] >> Query.hasNot [ Selector.tag "svg" ])
            , reads maya "wrong-guess" "Grandma guessed wrong"

            -- Undo is away from the turn, and says what it takes back.
            , reads maya "take-back" "Back to Sam's turn"
            , maya.checkView 200 (Query.find [ Selector.id "turn-bar" ] >> Query.hasNot [ Selector.id "take-back" ])
            , guessedRight maya "Old string"
            , hasNo maya "slip"
            , reads maya "guessed" "Old string"
            , maya.checkView 200 (Query.find [ Selector.id "open-answers" ] >> Query.hasNot [ Selector.text "Old string" ])

            -- The card is the same everywhere: it belongs to Dillon, and Grandma
            -- is a sticker on it. An open one has nobody on it.
            , T.group (List.map (isCard { words = "Old string", owner = "Dillon", sticker = Just "Grandma" }) [ maya, dillon, sam ])
            , maya.checkView 200 (Query.find [ Selector.id "open-answers" ] >> Query.hasNot [ Selector.class "creature" ])
            , T.group (List.map (\phone -> doesNotSee phone "Dillon wrote it") [ maya, dillon, sam ])
            , reads sam "turn-now" "Grandma, guess again"
            , reads dillon "turn-now" "Grandma gets another guess"
            , reads dillon "next-up" "Sam is next"
            , T.group (List.map (doesNotSee sam) [ "Spare keys", "Batteries", "Coupons" ])
            , reads dillon "spot-1" "out"
            , reads dillon "spot-2" "judge"
            , reads dillon "spot-3" "next"
            , reads dillon "spot-4" "up now"
            , reads dillon "spot-4" "1"
            , hasNo dillon "roster"
            , reads dillon "points-4" "1"
            , tap maya "next-prompt"
            , sees maya "2 people are still in"
            , tap maya "confirm-yes"
            , sees dillon "Dillon, you're the judge"
            , reads maya "points-4" "1"
            , reads maya "points-2" "1"
            , tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , everyoneAnswers dillon maya sam
            , tap dillon "start-reading"
            , sees sam "Maya guesses first"
            , guessedRight dillon "Batteries"
            , guessedRight dillon "Coupons"
            , sees dillon "Round over"
            , sees dillon "Unguessed"
            , doesNotSee dillon "Read them all out loud"

            -- Nobody can guess the judge, so Dillon's card is signed without a sticker.
            , isCard { words = "Old string", owner = "Dillon", sticker = Nothing } dillon
            , reads sam "turn-now" "Round over. Only Dillon was left to guess, so Maya gets that point too."

            -- Everybody finds out who wrote the rest, and where the points came from.
            , reads sam "unguessed" "Old string"
            , reads sam "unguessed" "Spare keys"
            , reads sam "note-2" "+2 for guesses, +1 for Dillon's answer"
            , reads sam "note-1" "+1 for judging"
            , hasNo sam "note-3"
            , reads sam "points-2" "4"
            , reads sam "points-1" "1"
            , tap dillon "next-prompt"
            , sees sam "Sam, you're the judge"
            , tap dillon "finish-things"
            , doesNotSee sam "Maya wins"
            , sees sam "And the winner is"
            , waits 3
            , sees sam "Maya wins"
            , waits 4
            , has sam "title-reveal"
            , waits 16
            , T.group (List.map (reads sam "awards") [ "Dillon", "Maya", "Sam", "Grandma" ])
            , doesNotSee sam "Spare keys"
            , tap dillon "switch-fishbowl"
            , maya.checkView 200 (Query.findAll [ Selector.class "swimmer-title" ] >> Query.count (Expect.equal 4))
            , has dillon "words-form-1"
            , sees maya "Maya, write 3 words"
            ]
        )
    , thingsNight "Things: the big screen says what is going on between people, and the titles quote what they wrote"
        (\dillon maya sam _ ->
            let
                guessed =
                    guessedRight maya

                nobodySays words =
                    T.group (List.map (\phone -> doesNotSee phone words) [ dillon, sam ])
            in
            [ tap maya "claim-judge"
            , types maya "own-prompt" "Things in the junk drawer"
            , submits maya "own-prompt-form"
            , everyoneAnswers dillon maya sam
            , tap maya "start-reading"
            , guessed "Old string"
            , isCard { words = "Old string", owner = "Dillon", sticker = Just "Sam" } dillon
            , hasNo dillon "reveal-fact"
            , hasNo dillon "haul"
            , tap maya "wrong-guess"
            , guessed "Batteries"
            , isCard { words = "Batteries", owner = "Sam", sticker = Just "Grandma" } dillon
            , reads dillon "turn-now" "Round over"
            , tap maya "next-prompt"
            , tap maya "claim-judge"
            , types maya "own-prompt" "Things you shouldn't say at a wedding"
            , submits maya "own-prompt-form"
            , T.group [ answers dillon 1 "Is there a refund?", answers maya 2 "Speak now", answers sam 3 "Which one is it?", answers sam 4 "Nice try" ]
            , tap maya "start-reading"
            , guessed "Nice try"
            , reads dillon "reveal-fact" "Sam gets Grandma back"
            , nobodySays "Speak now"
            , guessed "Is there a refund?"
            , reads dillon "note-3" "+2 for guesses, +1 for Maya's answer"

            -- Nothing is left to guess, so the judge's answer comes out too.
            , reads dillon "unguessed" "Speak now"
            , tap maya "next-prompt"
            , tap dillon "finish-things"
            , doesNotSee dillon "Sam wins the crown"
            , waits 40
            , reads dillon "crown-news" "Sam wins the crown"
            , reads sam "awards" "Is there a refund?"
            ]
        )
    , thingsNight "Things: a phone that slept into the next round starts with an empty answer"
        (\dillon maya sam _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , everyoneAnswers dillon maya sam
            , T.backendUpdate 100 (Types.Disconnected (Effect.Lamdera.sessionIdFromString "maya") maya.clientId)
            , tap dillon "start-reading"
            , tap dillon "next-prompt"
            , tap dillon "confirm-yes"
            , tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , T.backendUpdate 100 (Types.Connected (Effect.Lamdera.sessionIdFromString "maya") maya.clientId)
            , has maya "answer-form-2"
            , maya.checkView 500 (Query.find [ Selector.id "answer-2" ] >> Query.has [ Selector.attribute (valueIs "") ])
            ]
        )
    , thingsNight "Things: a phone that slept while the prompt was swapped starts with an empty answer"
        (\dillon maya sam _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , types maya "answer-2" "Spare keys"
            , T.backendUpdate 100 (Types.Disconnected (Effect.Lamdera.sessionIdFromString "maya") maya.clientId)
            , tap dillon "host-button"
            , tap dillon "tab-game"
            , tap dillon "change-prompt"
            , tap dillon "confirm-yes"
            , tap dillon "prompt-0"
            , T.backendUpdate 100 (Types.Connected (Effect.Lamdera.sessionIdFromString "maya") maya.clientId)
            , has maya "answer-form-2"
            , maya.checkView 500 (Query.find [ Selector.id "answer-2" ] >> Query.has [ Selector.attribute (valueIs "") ])
            ]
        )
    , thingsNight "Things: a dropped connection doesn't lose a half-written answer"
        (\dillon maya _ _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , types maya "answer-2" "Spare keys"
            , T.backendUpdate 100 (Types.Disconnected (Effect.Lamdera.sessionIdFromString "maya") maya.clientId)
            , T.backendUpdate 100 (Types.Connected (Effect.Lamdera.sessionIdFromString "maya") maya.clientId)
            , maya.checkView 500 (Query.find [ Selector.id "answer-2" ] >> Query.has [ Selector.attribute (valueIs "Spare keys") ])
            ]
        )
    , thingsNight "Things: the judge moves on without someone who wandered off"
        (\dillon maya sam _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , answers dillon 1 "Old string"
            , answers maya 2 "Spare keys"
            , tap dillon "read-early"
            , tap dillon "confirm-yes"
            , sees dillon "Spare keys"
            , doesNotSee sam "Sam's answer"
            , sees sam "Then say who wrote one"
            ]
        )
    , thingsNight "Things: a host rescues the answers when the judge's phone dies, and can undo"
        (\dillon maya sam _ ->
            [ tap maya "claim-judge"
            , tap maya "prompt-0"
            , everyoneAnswers dillon maya sam
            , tap maya "start-reading"
            , doesNotSee dillon "Spare keys"
            , tap dillon "host-button"
            , tap dillon "take-judge"
            , sees dillon "Spare keys"
            , doesNotSee maya "Spare keys"
            , tap dillon "points-plus-2"
            , tap dillon "host-next-prompt"
            , tap dillon "confirm-yes"
            , sees maya "is the judge"
            , tap dillon "undo"
            , sees dillon "Spare keys"
            , tap dillon "undo"
            , reads maya "points-2" "0"
            ]
        )
    , gameNight "The ending: awards, then wins that carry into the next game"
        (\dillon maya _ ->
            [ tap dillon "claim-clues"
            , tap dillon "start-clock"
            , waits 4
            , T.group (List.repeat 2 (tap dillon "got-it"))
            , tap dillon "start-clock"
            , T.group (List.repeat 2 (tap dillon "got-it"))
            , tap dillon "start-clock"
            , T.group (List.repeat 2 (tap dillon "got-it"))
            , hasNo maya "awards"
            , waits 3
            , sees maya "Coral wins"
            , hasNo maya "awards"

            -- One title at a time, and the title comes before the name.
            , waits 3
            , has dillon "title-reveal"
            , dillon.checkView 0 (Query.find [ Selector.id "title-reveal" ] >> Query.has [ Selector.text "goes to" ])
            , dillon.checkView 0 (Query.find [ Selector.id "title-reveal" ] >> Query.hasNot [ Selector.class "title-name" ])
            , waits 1.5
            , dillon.checkView 0 (Query.find [ Selector.id "title-reveal" ] >> Query.has [ Selector.class "title-name" ])
            , hasNo dillon "play-again"
            , waits 8
            , reads maya "awards" "Dillon"
            , reads maya "awards" "Maya"
            , seesNoWords maya
            , seesNoWords dillon
            , hasNo maya "wins"
            , tap dillon "play-again"
            , sees maya "1 win"
            , maya.checkView 200 (Query.findAll [ Selector.class "swimmer-title" ] >> Query.count (Expect.equal 2))
            ]
        )
    , gameNight "Anyone in a hurry can see all the titles at once"
        (\dillon maya _ ->
            [ tap dillon "claim-clues"
            , T.group (List.repeat 3 [ tap dillon "start-clock", tap dillon "got-it", tap dillon "got-it" ] |> List.concat)
            , waits 7
            , has dillon "title-reveal"
            , tap dillon "skip-titles"
            , has dillon "awards"
            , has dillon "play-again"
            , has maya "title-reveal"
            ]
        )
    , evening "The lobby: the first one done on each team is its captain and picks the ride"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , tap dillon "words-minus"
                , tap dillon "words-minus"
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ T.group (joins maya "Maya")
                                , reads dillon "tank-1" "First one done picks everything"
                                , hasNo dillon "ride-1"
                                , hasNo maya "captain-1"
                                , T.group (writes maya 2 [ "Karaoke" ])
                                , reads maya "captain-1" "You pick everything"
                                , sees maya "Put your phone away"
                                , hasNo dillon "captain-1"
                                , tap maya "pick-ride-1-Couch"
                                , reads dillon "ride-1" "Found it like this."
                                , T.group (writes dillon 1 [ "Lighthouse" ])
                                , has dillon "captain-0"
                                , dillon.checkView 200 (Query.find [ Selector.id "pick-ride-0-Couch" ] >> Query.has [ Selector.disabled True ])
                                , tap dillon "pick-ride-0-Santa'ssleigh"
                                , reads maya "ride-0" "Santa's sleigh"
                                , tap maya "show-off-2"
                                , tap dillon "start-game"
                                , tap dillon "skip-recap"
                                , reads dillon "lane-0" "Coral"
                                , dillon.checkView 200 (Query.find [ Selector.id "lane-1" ] >> Query.has [ Selector.attribute (Html.Attributes.attribute "aria-label" "Couch") ])
                                ]
                        ]
                    )
                ]
        ]
    , evening "The lobby: one job each for the early ones, and none for the last"
        [ opensPhone "dillon" "/" duo <|
            \dillon ->
                [ tap dillon "create-room"
                , T.group (joins dillon "Dillon")
                , tap dillon "words-minus"
                , tap dillon "words-minus"
                , withLink
                    (\link ->
                        [ opensPhone "maya" link handheld <|
                            \maya ->
                                [ T.group (joins maya "Maya")
                                , opensPhone "sam" link handheld <|
                                    \sam ->
                                        [ T.group (joins sam "Sam")
                                        , opensPhone "jo" link handheld <|
                                            \jo ->
                                                [ T.group (joins jo "Jo")
                                                , opensPhone "nana" link handheld <|
                                                    \nana ->
                                                        [ T.group (joins nana "Nana")
                                                        , reads dillon "tank-0" "First one done picks the ride"
                                                        , T.group (writes nana 5 [ "Karaoke" ])
                                                        , reads nana "captain-0" "You pick the ride"
                                                        , hasNo nana "pick-color-0-Flamingo"
                                                        , reads dillon "tank-0" "Next one done picks the color and the name"
                                                        , T.group (writes sam 3 [ "Lighthouse" ])
                                                        , reads sam "captain-0" "You pick the color and the name"
                                                        , hasNo sam "pick-ride-0-Couch"
                                                        , sam.checkView 200 (Query.find [ Selector.id "pick-color-0-Lagoon" ] >> Query.has [ Selector.disabled True ])
                                                        , tap sam "pick-color-0-Flamingo"
                                                        , reads dillon "tank-0" "Flamingo"
                                                        , tap sam "pick-name-0-1"
                                                        , dillon.checkView 200 (Query.find [ Selector.id "tank-0" ] >> Query.hasNot [ Selector.text "Flamingo" ])
                                                        , types sam "name-0" "The Night Shift"
                                                        , submits sam "name-form-0"
                                                        , reads dillon "tank-0" "The Night Shift"
                                                        , T.group (writes dillon 1 [ "Penguin" ])
                                                        , hasNo dillon "captain-0"
                                                        , T.group (writes maya 2 [ "Tuba" ])
                                                        , reads maya "captain-1" "You pick everything"
                                                        , has maya "pick-ride-1-Couch"
                                                        , has maya "pick-color-1-Kelp"
                                                        , has maya "pick-name-1-0"
                                                        , T.group (writes jo 4 [ "Kazoo" ])
                                                        , hasNo jo "captain-1"
                                                        , tap dillon "start-game"
                                                        , tap dillon "skip-recap"
                                                        , reads dillon "lane-0" "The Night Shift"
                                                        ]
                                                ]
                                        ]
                                ]
                        ]
                    )
                ]
        ]
    , gameNight "The score is a race, and scoring moves the boat"
        (\dillon maya _ ->
            [ dillon.checkView 200 (Query.find [ Selector.id "lane-0" ] >> Query.has [ Selector.attribute (Html.Attributes.attribute "data-along" "0") ])
            , tap dillon "claim-clues"
            , tap dillon "start-clock"
            , hasNo maya "lane-0"
            , tap dillon "got-it"
            , tap dillon "host-button"
            , tap dillon "end-turn"
            , tap dillon "skip-recap"
            , dillon.checkView 200 (Query.find [ Selector.id "lane-0" ] >> Query.hasNot [ Selector.attribute (Html.Attributes.attribute "data-along" "0") ])
            , waits 6
            , maya.checkView 200 (Query.find [ Selector.id "lane-1" ] >> Query.has [ Selector.attribute (Html.Attributes.attribute "data-along" "0") ])
            ]
        )
    , gameNight "The scoreboard says how close it is"
        (\dillon maya _ ->
            [ tap dillon "claim-clues"
            , tap dillon "start-clock"
            , tap dillon "got-it"
            , tap dillon "host-button"
            , tap dillon "end-turn"
            , waits 7
            , reads maya "standing" "Lagoon needs 1 to catch up"
            ]
        )
    , gameNight "Guessed words stay secret between turns, but a mistake can still be fixed"
        (\dillon maya _ ->
            [ tap dillon "claim-clues"
            , tap dillon "start-clock"
            , tap dillon "got-it"
            , tap dillon "host-button"
            , tap dillon "end-turn"
            , tap dillon "skip-recap"
            , waits 7
            , reads maya "last-turn" "Dillon got 1 word"
            , seesNoWords maya
            , hasNo maya "fix-words"
            , reads maya "total-0" "1"

            -- Folded away until somebody asks for it.
            , dillon.checkView 200 (Query.find [ Selector.id "fix-words" ] >> Query.has [ Selector.tag "summary" ])
            , tap dillon "take-back-0"
            , reads maya "total-0" "0"
            ]
        )
    , gameNight "Switching from Fishbowl to Things keeps everybody in the room"
        (\dillon maya link ->
            [ opensPhone "sam" link handheld <|
                \sam ->
                    [ T.group (joins sam "Sam")
                    , tap dillon "host-button"
                    , tap dillon "tab-game"
                    , tap dillon "host-switch-things"
                    , tap dillon "confirm-yes"
                    , sees maya "We're playing Things"
                    , sees dillon "3 people are in"
                    , tap dillon "start-game"
                    , sees sam "Dillon is the judge"
                    ]
            ]
        )
    , gameNight "The clock keeps time when a message is slow to arrive"
        (\dillon maya _ ->
            [ tap dillon "claim-clues"
            , tap dillon "start-clock"
            , waits 2
            , showsTheRightTime maya
            , maya.setNetworkLatency 0 { toBackendLatency = 0, toFrontendLatency = 900 }
            , tap dillon "skip"
            , waits 1.5
            , T.group (List.repeat 8 [ waits 0.25, showsTheRightTime maya ] |> List.concat)
            ]
        )
    , gameNight "A clock that starts out behind catches up at the next quick message"
        (\dillon maya _ ->
            [ maya.setNetworkLatency 0 { toBackendLatency = 0, toFrontendLatency = 900 }
            , fallsAsleep "maya" maya
            , wakesUp "maya" maya
            , tap dillon "claim-clues"
            , tap dillon "start-clock"
            , waits 2
            , maya.setNetworkLatency 0 { toBackendLatency = 0, toFrontendLatency = 0 }
            , tap dillon "skip"
            , waits 0.5
            , T.group (List.repeat 8 [ waits 0.25, showsTheRightTime maya ] |> List.concat)
            ]
        )
    , gameNight "Quick taps don't swallow the last five ticks"
        (\dillon _ _ ->
            [ tap dillon "claim-clues"

            -- A slow start puts this phone's redraws between the seconds, as
            -- they are on a real phone.
            , dillon.setNetworkLatency 0 { toBackendLatency = 0, toFrontendLatency = 60 }
            , tap dillon "start-clock"
            , waits 1
            , dillon.setNetworkLatency 0 { toBackendLatency = 0, toFrontendLatency = 0 }
            , waits 52
            , T.group (List.repeat 95 (dillon.click 70 (Dom.id "skip")))
            , waits 2
            , hasPlayed dillon "tick" 5
            , hasPlayed dillon "timesUp" 1
            ]
        )
    , deepNight "One team dives, the other shines the light"
        (\dillon maya sam grandma _ ->
            [ tap dillon "start-game"
            , sees maya "Dillon hides first"
            , has dillon "claim-hiding"
            , tap dillon "claim-hiding"
            , withSecret
                (\at ->
                    [ T.explain
                        { title = "Only this phone knows"
                        , why = "The hiding spot never leaves the server for anybody else, so nobody can find it by peeking."
                        , at = T.beside dillon.clientId (Dom.id "depth-tag")
                        }
                        [ reads dillon "depth-tag" (String.fromInt at ++ " m")
                        , T.group (List.map (\phone -> hasNo phone "depth-tag") [ maya, sam, grandma ])
                        , sees maya "Dillon is hiding"
                        ]
                    , tap dillon "said-it"
                    , sees dillon "Keep a straight face"
                    , sees sam "Where is Dillon hiding?"
                    , sees maya "Coral is choosing a depth"
                    , hasNo maya "dive"
                    , T.explain
                        { title = "Everybody watches the guess move"
                        , why = "Arguing about it out loud is the game, so each phone follows Sam's finger. Dillon has to keep a straight face."
                        , at = T.beside sam.clientId (Dom.id "depth-tag")
                        }
                        [ drags sam [ 20, 30, 55 ]
                        , reads maya "depth-tag" "55 m"
                        , reads dillon "depth-tag" "55 m"
                        ]
                    , tap sam "dive"
                    , waits 2
                    , T.explain
                        { title = "The other team gets a say"
                        , why = "They can score too, by pointing the flashlight the right way. So the divers must not be able to hold it."
                        , at = T.beside grandma.clientId (Dom.id "way-up")
                        }
                        [ sees sam "You're at 55 m"
                        , hasNo sam "shine"
                        , sees grandma "Which way is Dillon?"
                        , waits 2
                        , tap grandma "way-up"
                        , tap grandma "shine"
                        ]
                    , T.explain
                        { title = "Now everybody may know"
                        , why = "The spot shows up on all the phones at the same moment, after the search, so no screen spoils it for another."
                        , at = T.caption
                        }
                        [ sees sam "Lights out"
                        , hasNo sam "next-clue"
                        , waits 10
                        , T.group (List.map (\phone -> sees phone ("Dillon was at " ++ String.fromInt at ++ " m")) [ dillon, maya, sam, grandma ])
                        ]
                    , tap maya "next-clue"
                    , sees sam "Maya hides next"
                    ]
                )
            ]
        )
    , deepNight "First to four wins, and everybody gets a title"
        (\dillon maya sam grandma _ ->
            [ T.group (List.repeat 6 (tap dillon "first-to-minus"))
            , tap dillon "start-game"
            , hides dillon
            , withSecret
                (\at ->
                    [ drags sam [ at ]
                    , tap sam "dive"
                    , waits 2
                    , tap maya "way-down"
                    , tap maya "shine"
                    , waits 8
                    , sees grandma "Coral gets 4"
                    , sees grandma "Lagoon gets 0"
                    , reads sam "next-clue" "See who won"
                    , tap sam "next-clue"
                    , waits 4
                    , sees maya "Coral wins"
                    , waits 24
                    , T.group (List.map (reads maya "awards") [ "Dillon", "Maya", "Sam", "Grandma", "Spot on" ])
                    , tap dillon "play-again"
                    , sees maya "Dillon hides first"
                    ]
                )
            ]
        )
    , deepNight "The host can do anybody's job when a phone dies"
        (\dillon maya sam grandma _ ->
            [ tap dillon "start-game"
            , tap dillon "host-button"
            , tap dillon "hide-3"
            , sees maya "Sam hides first"
            , tap sam "claim-hiding"
            , tap dillon "hide-here"
            , sees dillon "You're hiding here"
            , hasNo sam "said-it"
            , tap dillon "said-it"
            , tap dillon "put-away"
            , hasNo dillon "put-away"
            , sees dillon "Coral is choosing a depth"
            , tap dillon "deeper"
            , reads maya "depth-tag" "51 m"
            , tap dillon "host-dive"
            , sees dillon "Lagoon has the flashlight"
            , tap dillon "dive-again"
            , sees grandma "Coral is choosing a depth"
            , tap dillon "host-dive"
            , tap dillon "host-shine-up"
            , waits 10
            , sees maya "Sam was at"
            , tap dillon "host-next-clue"
            , tap dillon "skip-clue"
            , sees sam "Dillon hides next"
            ]
        )
    , deepNight "A phone that keeps still shows the score without the search"
        (\dillon maya sam grandma _ ->
            [ tap dillon "start-game"
            , sam.portEvent 0 "fromPhone" (Encode.object [ ( "keepStill", Encode.bool True ) ])
            , hides dillon
            , sees sam "Where is Dillon hiding?"
            , drags sam [ 60 ]
            , tap sam "dive"
            , waits 2
            , tap maya "way-up"
            , tap maya "shine"
            , waits 0.5
            , sees sam "Dillon was at"
            , doesNotSee grandma "Dillon was at"
            ]
        )
    , deepNight "A phone that was asleep goes straight to the score"
        (\dillon maya sam grandma link ->
            [ tap dillon "start-game"
            , hides dillon
            , sees sam "Where is Dillon hiding?"
            , drags sam [ 60 ]
            , tap sam "dive"
            , waits 2
            , tap maya "way-up"
            , tap maya "shine"
            , opensPhone "late" link handheld <|
                \late ->
                    [ tap late "watch"
                    , sees late "Dillon was at"
                    , tap grandma "my-creature-4"
                    ]
            ]
        )
    , hostVanishes "When two phones drop at the same moment, somebody can still take over as host" "maya" "dillon"
    , hostVanishes "It doesn't matter which of them drops first" "dillon" "maya"
    , thingsNight "Things: undo asks before it throws answers away"
        (\dillon maya sam _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , everyoneAnswers dillon maya sam
            , tap dillon "start-reading"
            , tap dillon "host-button"

            -- A double tap, quicker than the server can answer.
            , dillon.click 200 (Dom.id "undo")
            , dillon.click 20 (Dom.id "undo")
            , sees maya "Every answer is in"
            , tap dillon "undo"
            , sees dillon "Everybody's answers are thrown away"
            , sees maya "Every answer is in"
            , tap dillon "confirm-no"
            , sees maya "Every answer is in"
            , tap dillon "undo"
            , tap dillon "confirm-yes"
            , sees maya "Dillon is picking a prompt"
            ]
        )
    , thingsNight "Things: a double tap can't count twice, skip somebody or skip the round"
        (\dillon maya sam _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , everyoneAnswers dillon maya sam
            , tap dillon "start-reading"
            , dillon.click 200 (Dom.id "wrong-guess")
            , dillon.click 10 (Dom.id "wrong-guess")
            , sees sam "Sam, guess out loud"
            , guessedRight dillon "Spare keys"

            -- It has gone to the pile of guessed ones, so there is nothing to tap twice.
            , isCard { words = "Spare keys", owner = "Maya", sticker = Just "Sam" } dillon
            , reads sam "points-3" "1"
            , tap dillon "next-prompt"
            , sees dillon "2 people are still in"
            , sees sam "Sam, guess again"
            , tap dillon "confirm-no"
            , guessedRight dillon "Coupons"
            , sees dillon "Round over"
            , tap dillon "next-prompt"
            , sees sam "is the judge"
            ]
        )
    , thingsNight "Things: everybody is told that the writer owns up"
        (\dillon maya sam _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , everyoneAnswers dillon maya sam
            , tap dillon "start-reading"
            , sees dillon "When the writer owns up"
            , tap dillon "wrong-guess"
            , tap dillon "take-back"
            , tap dillon "wrong-guess"
            , sees maya "If it's yours, own up, and Dillon marks it"
            , sees sam "Say who wrote what. Dillon marks it."

            -- It is still there after somebody has been caught.
            , guessedRight dillon "Spare keys"
            , tap dillon "wrong-guess"
            , sees maya "If it's yours, own up, and Dillon marks it"
            , dillon.checkView 200 (Query.find [ Selector.id "open-answers" ] >> Query.has [ labelled "Grandma got this right" ])
            ]
        )
    , thingsNight "Things: the judge can fix a wrong tap, or say that somebody else is up"
        (\dillon maya sam _ ->
            [ tap maya "claim-judge"
            , tap maya "prompt-0"
            , everyoneAnswers dillon maya sam
            , tap maya "start-reading"
            , guessedRight maya "Old string"
            , reads dillon "points-3" "1"
            , reads maya "take-back" "Undo Sam's point"
            , tap maya "take-back"
            , hasNo maya "take-back"
            , reads dillon "points-3" "0"
            , hasNo dillon "reveal"
            , doesNotSee dillon "Old string"
            , tap maya "wrong-guess"
            , sees dillon "Grandma is guessing"
            , tap maya "take-back"
            , sees dillon "Sam guesses first"
            , tap maya "spot-1"
            , sees dillon "Dillon, guess out loud"

            -- Dillon can't have guessed Dillon.
            , guessedRight maya "Old string"
            , reads maya "slip" "Dillon wrote that one"
            , hasNo dillon "reveal"
            , reads dillon "points-1" "0"
            ]
        )
    , thingsNight "Things: an answer still being typed survives when reading starts without it"
        (\dillon maya sam _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , answers dillon 1 "Old string"
            , answers maya 2 "Spare keys"
            , types sam "answer-3" "Batteries for the remote"
            , tap dillon "read-early"
            , tap dillon "confirm-yes"
            , sees sam "They started without Sam's answer"
            , doesNotSee maya "They started without"
            , tap dillon "host-button"
            , tap dillon "undo"
            , has sam "answer-form-3"
            , sam.checkView 300 (Query.find [ Selector.id "answer-3" ] >> Query.has [ Selector.attribute (valueIs "Batteries for the remote") ])
            , submits sam "answer-form-3"
            , sees dillon "Waiting for Grandma"
            ]
        )
    , thingsNight "Things: the host is asked too before leaving somebody's answer out"
        (\dillon maya _ _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , answers dillon 1 "Old string"
            , tap dillon "host-button"
            , tap dillon "host-start-reading"
            , sees dillon "Read only the answers that are in?"
            , has maya "answer-form-2"
            , tap dillon "confirm-yes"
            , sees maya "Round over"
            ]
        )
    , thingsNight "A new phone carries on as whoever's phone died, points and all"
        (\dillon maya sam link ->
            [ tap maya "claim-judge"
            , tap maya "prompt-0"
            , everyoneAnswers dillon maya sam
            , tap maya "start-reading"
            , guessedRight maya "Old string"
            , fallsAsleep "maya" maya
            , opensPhone "spare" link handheld <|
                \spare ->
                    [ hasNo spare "its-me-1"
                    , hasNo spare "its-me-3"
                    , tap spare "its-me-2"
                    , sees spare "Carry on as Maya"
                    , tap spare "confirm-yes"

                    -- Maya was judging, so the answers come along.
                    , sees spare "Spare keys"
                    , reads spare "turn-bar" "Sam is up"
                    , guessedRight spare "Coupons"
                    , reads dillon "points-2" "1"
                    , reads dillon "points-3" "3"
                    , dillon.checkView 200 (Query.findAll [ Selector.class "tally" ] >> Query.count (Expect.equal 4))
                    , wakesUp "maya" maya
                    , has maya "join-form"
                    , hasNo maya "its-me-2"
                    , doesNotSee maya "Batteries"
                    ]
            ]
        )
    , thingsNight "Somebody whose phone died can carry on at a friend's phone"
        (\dillon maya sam _ ->
            [ tap dillon "claim-judge"
            , tap dillon "prompt-0"
            , fallsAsleep "maya" maya
            , tap dillon "host-button"
            , tap dillon "tab-people"
            , tap dillon "host-add-person"
            , tap dillon "its-me-2"
            , tap dillon "confirm-yes"
            , hasNo dillon "join-form"
            , answers dillon 1 "Old string"
            , answers dillon 2 "Spare keys"
            , sees sam "Sam's answer"
            ]
        )
    , deepNight "Hiding on a teammate's phone, it can be passed back to dive"
        (\dillon maya sam grandma _ ->
            [ tap dillon "start-game"
            , tap sam "claim-hiding"
            , sees sam "You're hiding here"
            , tap sam "said-it"
            , sees sam "Keep a straight face"
            , tap sam "put-away"
            , sees sam "Where is Dillon hiding?"
            , drags sam [ 60 ]
            , tap sam "dive"
            , waits 2
            , sees grandma "Which way is Dillon?"
            ]
        )
    , deepNight "Hiding on the other team's phone, it can still shine the light"
        (\dillon maya sam grandma _ ->
            [ tap dillon "start-game"
            , tap maya "claim-hiding"
            , tap maya "said-it"
            , tap maya "put-away"
            , sees maya "Coral is choosing a depth"
            , drags sam [ 60 ]
            , tap sam "dive"
            , waits 2
            , tap maya "way-up"
            , tap maya "shine"
            , waits 11
            , sees grandma "Dillon was at"
            ]
        )
    , deepNight "When a team has nobody left to dive, anybody can, without the host"
        (\dillon maya sam grandma _ ->
            [ tap dillon "start-game"
            , tap dillon "host-button"
            , tap dillon "tab-people"
            , tap dillon "person-3"
            , tap dillon "remove-3"
            , tap dillon "confirm-yes"
            , tap dillon "host-close"
            , sees maya "Anybody can dive"
            , hides dillon
            , sees maya "anybody can dive"
            , drags maya [ 60 ]
            , tap maya "dive"
            , waits 2
            , tap grandma "way-up"
            , tap grandma "shine"
            , waits 11
            , sees maya "Dillon was at"
            , tap maya "next-clue"
            , sees grandma "Maya hides next"
            ]
        )
    , deepNight "Shuffling teams asks first once a game is going"
        (\dillon maya _ _ _ ->
            [ tap dillon "host-button"
            , tap dillon "host-shuffle"
            , hasNo dillon "confirm-yes"
            , tap dillon "host-close"
            , tap dillon "start-game"
            , tap dillon "host-button"
            , tap dillon "tab-people"
            , teamsStay (tap dillon "host-shuffle")
            , sees dillon "Undo can't put them back"
            , teamsStay (tap dillon "confirm-no")
            , tap dillon "host-shuffle"
            , tap dillon "confirm-yes"
            , hasNo dillon "confirm-yes"
            , hiderIsOnTheirTeam
            , sees maya "hides first"
            ]
        )
    ]


{-| Two phones drop so close together that the second is gone before the server
has finished telling the room about the first.
-}
hostVanishes : String -> String -> String -> EndToEnd
hostVanishes name first second =
    thingsNight name
        (\dillon maya sam _ ->
            let
                drops after session =
                    T.backendUpdate after
                        (Types.Disconnected (Effect.Lamdera.sessionIdFromString session)
                            (if session == "maya" then
                                maya.clientId

                             else
                                dillon.clientId
                            )
                        )
            in
            [ drops 1000 first
            , drops 0 second
            , waits 1
            , tap sam "become-host"
            , has sam "host-button"
            ]
        )


teamsNow : BackendModel -> List (List Int)
teamsNow backend =
    Dict.values backend.rooms |> List.map (.players >> Dict.values >> List.map .team)


teamsStay : Step -> Step
teamsStay step =
    T.andThen 100
        (\before ->
            [ step
            , T.checkState 300
                (\after ->
                    if teamsNow before.backend == teamsNow after.backend then
                        Ok ()

                    else
                        Err "The teams changed"
                )
            ]
        )


hiderIsOnTheirTeam : Step
hiderIsOnTheirTeam =
    T.checkState 200
        (\data ->
            case Dict.values data.backend.rooms |> List.map (\room -> ( room.phase, room.players )) of
                [ ( Game.PlayingDeep game, players ) ] ->
                    if (game.state.hider |> Maybe.andThen (\id -> Dict.get id players) |> Maybe.map .team) == Just game.state.team then
                        Ok ()

                    else
                        Err "Whoever is hiding isn't on the team that's up"

                _ ->
                    Err "Nobody is playing Deep Down"
        )


valueIs : String -> Html.Attribute msg
valueIs =
    Html.Attributes.value
