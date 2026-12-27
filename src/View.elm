module View exposing (chosenCreature, givingClues, isSharedScreen, runningUntil, secondsUntil, view, wordsFor)

import Awards
import Bowl
import Browser
import Creature
import Dares
import DeepScreens
import DeepStyle
import Dict
import Finale
import Game exposing (Action(..), Clock(..), Job(..), Mode(..), PlayerId, TeamId)
import Graph
import Hats
import Html exposing (Html, button, div, h1, h2, p, span, text)
import Html.Attributes as Attr exposing (class, classList, disabled, id)
import Html.Events exposing (onClick, onInput, onSubmit)
import Html.Keyed
import Html.Lazy
import Icon
import Medal
import MomentsScreen
import MomentsStyle
import QRCode
import Quiet
import Race
import Recap
import RecapScreen
import Rides exposing (Ride)
import RoomView exposing (GameView, LastTurnView, Moment(..), Person, RoomView, TurnView)
import Standing
import Story
import Style
import TeamColor exposing (TeamColor)
import Things
import ThingsScreens
import ThingsStyle
import Titles
import Turns
import Types exposing (..)
import Ui exposing (confirmation, findPerson, listNames, plural, possessive, stepper, teamClass, teamName)
import Vessel


view : FrontendModel -> Browser.Document FrontendMsg
view model =
    { title =
        case model.room of
            InRoom room ->
                "Yarrcade " ++ room.code

            PlayingMoments _ ->
                "Key moments - Yarrcade"

            _ ->
                "Yarrcade"
    , body =
        case model.room of
            PlayingMoments moments ->
                [ Html.Lazy.lazy MomentsStyle.view (), MomentsScreen.view onePhone moments ]

            _ ->
                [ Html.node "style" [] [ text (Style.css ++ ThingsStyle.css ++ DeepStyle.css) ], onePhone model ]
    }


{-| Everything on one phone.
-}
onePhone : FrontendModel -> Html FrontendMsg
onePhone model =
    case model.room of
        NoRoom ->
            homeScreen model Nothing

        Opening _ ->
            div [ class "app center" ]
                [ div [ class "loading" ] [ Bowl.view { level = 0.6, bubbles = 5, mostBubbles = 5, creatures = [ Hats.own 0 ] } ]
                , p [ class "lead" ] [ text "Finding the room" ]
                ]

        Missing code ->
            homeScreen model (Just code)

        InRoom room ->
            roomScreen model (Finale.withCrown model room)

        MeetingRegulars showing ->
            regularsScreen showing

        PlayingMoments moments ->
            MomentsScreen.view onePhone moments



-- THE REGULARS


{-| Every hat on every head, for checking that they all sit well.
-}
fittings : Html msg
fittings =
    div [ class "fittings" ]
        (h2 [] [ text "What they might steal" ]
            :: List.map
                (\index ->
                    div [ class "fitting" ]
                        (List.map (\hat -> Creature.wearing { emblem = index, hat = hat }) (Nothing :: List.map Just (Hats.all ++ [ Hats.Crown ])))
                )
                (List.range 0 (Game.emblemCount - 1))
        )


{-| A page for looking at the creatures, at /creatures. Tapping one puts it in
the bowl and has it do its thing right away.
-}
regularsScreen : { inBowl : Int, times : Int } -> Html FrontendMsg
regularsScreen { inBowl, times } =
    let
        everyone =
            List.range 0 (Game.emblemCount - 1)

        neighbour step =
            modBy Game.emblemCount (inBowl + step)

        showingOff index =
            index == inBowl && times > 0

        -- A new key starts the movement from the top.
        key index =
            if showingOff index then
                String.fromInt index ++ "-" ++ String.fromInt times

            else
                String.fromInt index

        regular index =
            button
                [ classList [ ( "regular", True ), ( "showing-off", showingOff index ) ]
                , id ("show-" ++ String.fromInt index)
                , onClick (ShowedOff index)
                ]
                [ Html.Keyed.node "div" [ class "bob" ] [ ( key index, Creature.view index ) ]
                , span [ class "regular-name" ] [ text (Creature.name index) ]
                , span [] [ text (Creature.persona index) ]
                ]
    in
    div [ class "app regulars" ]
        [ div [ class "regulars-bowl" ]
            [ h1 [] [ text "Meet the regulars" ]
            , p [ class "lead" ] [ text "Each one does its thing every ten seconds or so. Tap one to see it now." ]
            , Html.Keyed.node "div"
                [ id "team-bowl" ]
                [ ( String.fromInt times
                  , div [ classList [ ( "showing-off", times > 0 ) ] ]
                        [ Bowl.withTeam (Hats.own inBowl) { level = 0.86, bubbles = 7, mostBubbles = 7, creatures = List.map Hats.own [ neighbour 5, neighbour 9 ] } ]
                  )
                ]
            ]
        , div [ class "regulars-tank" ] (List.map regular everyone)
        , div [ class "titles-shelf", id "titles" ]
            [ h2 [] [ text "What they might call you" ]
            , div [ class "titles-list" ]
                (List.map
                    (\title -> div [ class "title-sample" ] [ Medal.view title, span [] [ text (Titles.name title) ] ])
                    Awards.all
                )
            ]
        , fittings
        ]



-- READING THE MODEL


{-| When the clock will hit zero, in server time.
-}
runningUntil : FrontendModel -> Maybe Int
runningUntil model =
    case model.room of
        InRoom room ->
            case Maybe.map .moment room.game of
                Just (Guessing turn) ->
                    case turn.clock of
                        Running end ->
                            Just end

                        Paused _ ->
                            Nothing

                _ ->
                    Nothing

        _ ->
            Nothing


{-| This phone is in the clue giver's hand.
-}
givingClues : FrontendModel -> Bool
givingClues model =
    case model.room of
        InRoom room ->
            case Maybe.map .moment room.game of
                Just (Guessing turn) ->
                    turn.mine

                _ ->
                    False

        _ ->
            False


msLeft : FrontendModel -> Clock -> Int
msLeft model clock =
    Game.remainingMs (model.now + model.serverAhead) clock


{-| The seconds on the clock, as people see them, if it hits zero at `end`.
-}
secondsUntil : Int -> FrontendModel -> Int
secondsUntil end model =
    wholeSeconds (msLeft model (Running end))


{-| The creature this phone would join as: the one picked, or the next one free.
-}
chosenCreature : FrontendModel -> Int
chosenCreature model =
    case model.room of
        InRoom room ->
            Game.freeEmblem (List.map .emblem room.people) model.creature

        _ ->
            model.creature


{-| What is being typed wins over what the server last sent, so that typing never
jumps.
-}
wordsFor : PlayerId -> FrontendModel -> List String
wordsFor player model =
    case model.room of
        InRoom room ->
            let
                saved =
                    List.filter (\mine -> mine.id == player) room.mine
                        |> List.head
                        |> Maybe.map .words
                        |> Maybe.withDefault []

                typed =
                    Dict.get player model.drafts |> Maybe.withDefault []
            in
            typed ++ List.drop (List.length typed) saved |> List.take room.wordsPerPlayer

        _ ->
            []


roundTitle : Int -> String
roundTitle round =
    case round of
        1 ->
            "Describe it"

        2 ->
            "Act it out"

        _ ->
            "One word"


roundRule : Int -> String
roundRule round =
    case round of
        1 ->
            "Say anything except the word itself or what it rhymes with."

        2 ->
            "No talking. Same words as last round."

        _ ->
            "Say a single word. Same words again."



-- HOME


homeScreen : FrontendModel -> Maybe String -> Html FrontendMsg
homeScreen model missing =
    div [ class "app home" ]
        [ div [ class "home-tank" ] []
        , div [ class "home-bowl" ] [ Bowl.view { level = 0.8, bubbles = 9, mostBubbles = 9, creatures = List.map Hats.own [ 0, 2, 5 ] } ]
        , div [ class "home-words" ]
            [ h1 [] [ text "Yarrcade" ]
            , p [ class "lead" ] [ text "Party games for everyone in the room." ]
            , button [ class "primary", id "create-room", onClick PressedCreateRoom ] [ text "Start a room" ]
            , Html.form [ class "code-form", id "code-form", onSubmit PressedOpenCode ]
                [ Html.label [ Attr.for "code-input" ] [ text "Or join with a room code" ]
                , div [ class "code-row" ]
                    [ Html.input
                        [ id "code-input"
                        , Attr.value model.codeDraft
                        , onInput TypedCode
                        , Attr.placeholder "4 letters"
                        , Attr.autocomplete False
                        , Attr.attribute "autocapitalize" "characters"
                        , Attr.attribute "autocorrect" "off"
                        , Attr.attribute "enterkeyhint" "go"
                        ]
                        []
                    , button [ class "secondary", id "open-code", disabled (String.length model.codeDraft /= 4) ] [ text "Join" ]
                    ]
                ]
            , case missing of
                Just code ->
                    p [ class "notice", Attr.attribute "role" "alert" ]
                        [ text ("There's no room called " ++ code ++ ". Check the code, or start a new room.") ]

                Nothing ->
                    text ""
            ]
        ]



-- ROOM


roomScreen : FrontendModel -> RoomView -> Html FrontendMsg
roomScreen model room =
    let
        needsName =
            model.adding || (List.isEmpty room.mine && not model.watching)

        -- A turn on this phone always wins, so a passed-around phone never gets
        -- stuck behind a form.
        clueTurn =
            room.game
                |> Maybe.andThen
                    (\game ->
                        case game.moment of
                            GettingReady turn ->
                                onlyMine turn (readyScreen room game turn)

                            Guessing turn ->
                                onlyMine turn (clueScreen model room game turn)

                            BetweenRounds turn ->
                                onlyMine turn (nextRoundScreen model room game turn)

                            _ ->
                                Nothing
                    )

        judging =
            room.things |> Maybe.andThen (ThingsScreens.judgeScreen model room)

        hiding =
            room.deep |> Maybe.andThen (DeepScreens.hidingScreen room)

        onlyMine turn screen =
            if turn.mine then
                Just screen

            else
                Nothing
    in
    div [ classList [ ( "app room", True ), ( "with-host", model.hostOpen && room.isHost ) ] ]
        [ div [ class "stage" ]
            [ case List.filterMap identity [ clueTurn, judging, hiding ] of
                screen :: _ ->
                    screen

                [] ->
                    if needsName then
                        joinScreen model room

                    else
                        case ( room.game, room.things, room.deep ) of
                            ( Just game, _, _ ) ->
                                gameScreen model room game

                            ( _, Just things, _ ) ->
                                ThingsScreens.screen model room things

                            ( _, _, Just deep ) ->
                                DeepScreens.screen model room deep

                            _ ->
                                case room.mode of
                                    Fishbowl ->
                                        lobbyScreen model room

                                    Things ->
                                        thingsLobby model room

                                    DeepDown ->
                                        deepLobby model room
            , corner model room
            , entrance model room
            ]
        , if clueTurn /= Nothing || Quiet.isQuiet model room then
            text ""

          else
            audience model room
        , if model.hostOpen && room.isHost then
            hostPanel model room

          else
            text ""
        ]


{-| Somebody just joined: their creature swims up to meet the room.
-}
entrance : FrontendModel -> RoomView -> Html FrontendMsg
entrance model room =
    Html.Keyed.node "div"
        [ class "entrances", Attr.attribute "aria-live" "polite" ]
        (List.take 1 model.arrivals
            |> List.filterMap (Just >> findPerson room)
            |> List.map
                (\person ->
                    ( String.fromInt person.id
                    , div [ class "entrance", id "entrance" ]
                        [ div [ class "entrance-creature showing-off" ] [ Creature.wearing person ]
                        , div [ class "entrance-words" ]
                            [ p [ class "entrance-name" ] [ text person.name ]
                            , p [] [ text (Creature.persona person.emblem) ]
                            ]
                        ]
                    )
                )
        )


{-| Creatures that pop up along the bottom edge when their people tap them.
Everybody has their own spot, so two at once don't cover each other.
-}
audience : FrontendModel -> RoomView -> Html FrontendMsg
audience model room =
    let
        spot index =
            String.fromFloat (100 * (toFloat index + 0.5) / toFloat (List.length room.people)) ++ "%"

        guessing =
            case Maybe.map .moment room.game of
                Just (Guessing _) ->
                    True

                _ ->
                    False

        pop index person =
            List.filter (\one -> one.player == person.id) model.audience
                |> List.head
                |> Maybe.map
                    (\one ->
                        -- A new key starts the movement from the top.
                        ( String.fromInt person.id ++ "-" ++ String.fromInt one.from
                        , div [ class "peek showing-off", Attr.style "left" (spot index) ]
                            [ Creature.wearing person
                            , span [ class "peek-name" ] [ text person.name ]
                            ]
                        )
                    )
    in
    if List.isEmpty model.audience then
        text ""

    else
        Html.Keyed.node "div" [ classList [ ( "audience", True ), ( "by-the-bowl", guessing ) ], id "audience" ] (List.indexedMap pop room.people |> List.filterMap identity)


{-| Everybody's own creature stays on their phone all game, to tap whenever they
aren't the ones guessing. In the lobby they tap it in its tank instead.
-}
myCreatures : FrontendModel -> RoomView -> List (Html FrontendMsg)
myCreatures model room =
    let
        givingCluesHere =
            case Maybe.map .moment room.game of
                Just (Guessing turn) ->
                    turn.mine

                _ ->
                    False

        creature mine =
            button
                [ classList
                    [ ( "my-creature", True )
                    , ( "showing-off", List.any (\one -> one.player == mine.id) model.audience )
                    ]
                , id ("my-creature-" ++ String.fromInt mine.id)
                , onClick (Did (ShowOff mine.id))
                , Attr.attribute "aria-label" ("Make " ++ possessive mine.name ++ " creature show off")
                ]
                [ Creature.wearing mine ]
    in
    if RoomView.inLobby room || givingCluesHere then
        []

    else
        List.filter .mayShowOff room.mine |> List.take 3 |> List.map creature


{-| The screen everybody looks at, and listens to. The host's phone does it until
there is a TV or laptop for it, and again if that one drops.
-}
isSharedScreen : FrontendModel -> RoomView -> Bool
isSharedScreen model room =
    model.watching || (room.isHost && not room.sharedScreen)


{-| Your creature, the sound switch on any screen that makes sounds, and the way
into the host controls, in the same place on every screen.
-}
corner : FrontendModel -> RoomView -> Html FrontendMsg
corner model room =
    let
        -- Nobody else makes the sounds, so it says why the room is quiet.
        silentScreen =
            model.watching && model.muted
    in
    div [ class "corners" ]
        (myCreatures model room
            ++ [ if model.watching || (isSharedScreen model room && not model.hostOpen) then
                    button
                        [ classList [ ( "corner", True ), ( "sound", not silentScreen ) ]
                        , id "mute"
                        , onClick PressedMute
                        , Ui.pressed model.muted
                        , Attr.attribute "aria-label" "Mute"
                        ]
                        [ if model.muted then
                            Icon.soundOff

                          else
                            Icon.soundOn
                        , if silentScreen then
                            text "Sound is off"

                          else
                            text ""
                        ]

                 else
                    text ""
               , hostCorner model room
               ]
        )


hostCorner : FrontendModel -> RoomView -> Html FrontendMsg
hostCorner model room =
    if room.isHost then
        if model.hostOpen then
            text ""

        else
            button [ class "corner", id "host-button", onClick PressedHost ] [ Icon.tools, text "Host" ]

    else if not room.hostHere then
        button [ class "corner", id "become-host", onClick (Did BecomeHost) ] [ Icon.tools, span [ class "host-away" ] [ text "Host is away." ], text "Take over" ]

    else
        text ""



-- JOINING


joinScreen : FrontendModel -> RoomView -> Html FrontendMsg
joinScreen model room =
    let
        chosen =
            chosenCreature model

        everyoneTaken =
            List.length room.people >= Game.emblemCount

        choice index =
            let
                owner =
                    List.filter (\person -> person.emblem == index) room.people |> List.head
            in
            button
                [ classList [ ( "choice", True ), ( "chosen", index == chosen ) ]
                , id ("creature-" ++ String.fromInt index)
                , Attr.type_ "button"
                , disabled (owner /= Nothing && not everyoneTaken)
                , onClick (PickedCreature index)
                , Attr.attribute "aria-pressed"
                    (if index == chosen then
                        "true"

                     else
                        "false"
                    )
                , Attr.attribute "aria-label"
                    (case owner of
                        Just person ->
                            Creature.name index ++ ", taken by " ++ person.name

                        Nothing ->
                            Creature.name index
                    )
                ]
                [ Creature.view index ]
    in
    Html.form [ class "join", id "join-form", onSubmit PressedJoin ]
        [ div [ class "join-me" ]
            [ div [ class "join-tank" ]
                [ Html.Keyed.node "div"
                    [ class "join-creature" ]
                    [ ( String.fromInt chosen, div [ class "arrive" ] [ Creature.view chosen ] ) ]
                , p [ class "join-kind" ] [ text (Creature.name chosen) ]
                ]
            , p [ class "join-persona" ] [ text (Creature.persona chosen) ]
            , Html.label [ Attr.for "name-input" ]
                [ text
                    (if model.adding then
                        "Who else is playing?"

                     else
                        "What's your name?"
                    )
                ]
            , Html.input
                [ id "name-input"
                , Attr.value model.nameDraft
                , onInput TypedName
                , Attr.placeholder "Name"
                , Attr.maxlength 20
                , Attr.autocomplete False
                , Attr.attribute "autocapitalize" "words"
                , Attr.attribute "enterkeyhint" "go"
                ]
                []
            , carryOn model room
            ]
        , div [ class "join-pick" ]
            [ h2 [] [ text "Pick your creature" ]
            , div [ class "choices" ] (List.map choice (List.range 0 (Game.emblemCount - 1)))
            ]
        , div [ class "join-go" ]
            [ button [ class "primary", id "join", Attr.type_ "submit", disabled (String.trim model.nameDraft == "") ] [ text "Jump in" ]
            , if model.adding then
                button [ class "quiet", id "cancel-add", Attr.type_ "button", onClick PressedCancelAdd ] [ text "Never mind" ]

              else
                button [ class "quiet", id "watch", Attr.type_ "button", onClick PressedWatch ] [ text "Just use this as a screen" ]
            ]
        ]


{-| For somebody whose phone has died. Only people whose phones have gone quiet
are offered, so nobody can be pushed out of their own.
-}
carryOn : FrontendModel -> RoomView -> Html FrontendMsg
carryOn model room =
    let
        away =
            List.filter (not << .here) room.people

        asked =
            List.filter (\person -> model.confirming == Just (CarryOnAs person.id)) away
    in
    case ( away, asked ) of
        ( [], _ ) ->
            text ""

        ( _, person :: _ ) ->
            confirmation ("Carry on as " ++ person.name ++ "? This phone takes over from their old one.") "Carry on" (CarryOnAs person.id)

        _ ->
            div [ class "carry-on" ]
                [ p [] [ text "Already playing, on another phone?" ]
                , div [ class "chips" ]
                    (List.map
                        (\person ->
                            button
                                [ class "chip", id ("its-me-" ++ String.fromInt person.id), Attr.type_ "button", onClick (Asked (CarryOnAs person.id)) ]
                                [ Creature.wearing person, text ("I'm " ++ person.name) ]
                        )
                        away
                    )
                ]



-- LOBBY


lobbyScreen : FrontendModel -> RoomView -> Html FrontendMsg
lobbyScreen model room =
    let
        stillWriting =
            List.filter (not << .finalized) room.people

        writing =
            List.filter (not << .finalized) room.mine |> List.head

        done =
            List.filter .finalized room.mine

        -- A guest who is done has nothing left to do but put the phone away.
        guestDone =
            not room.isHost && writing == Nothing && not (List.isEmpty done)

        canSteal =
            List.any (\person -> stealing room person /= Nothing) room.people

        doneWriting =
            if List.isEmpty done then
                text ""

            else
                div [ class "done" ]
                    (List.map
                        (\mine ->
                            div [ class "done-row" ]
                                [ span [] [ text (possessive mine.name ++ " words are in the bowl") ]
                                , button [ class "small", id ("unfinalize-" ++ String.fromInt mine.id), onClick (Did (Unfinalize mine.id)) ] [ text "Edit" ]
                                ]
                        )
                        done
                    )

        commands =
            if writing == Nothing then
                List.filter (jobsHere room >> List.isEmpty >> not) room.fleet

            else
                []

        ready =
            List.isEmpty stillWriting && not (List.isEmpty room.people)
    in
    div [ classList [ ( "lobby", True ), ( "stealing", guestDone && canSteal ), ( "hosting", room.isHost && writing == Nothing && not (List.isEmpty room.people) ) ] ]
        [ gameSwitch room
        , div [ class "lobby-me" ]
            [ case writing of
                Just mine ->
                    wordsForm model room mine (List.length stillWriting)

                Nothing ->
                    if guestDone then
                        div [ class "phone-away" ]
                            ((if List.isEmpty commands then
                                [ div [ class "away-bowl" ]
                                    [ Bowl.view
                                        { level = 0.85
                                        , bubbles = room.wordsPerPlayer * List.length done
                                        , mostBubbles = room.wordsPerPlayer * List.length done
                                        , creatures = List.map Ui.look done
                                        }
                                    ]
                                , h1 [] [ text "Your words are in" ]
                                ]

                              else
                                List.map (teamPicks model room { bigPicture = True }) commands
                             )
                                ++ [ p [ class "lead" ]
                                        [ text
                                            (if canSteal then
                                                "Put your phone away, or steal a hat first. Tap somebody whose hat you like. What you have on when the game starts, you wear all game."

                                             else
                                                "Put your phone away. Somebody else's is keeping time."
                                            )
                                        ]
                                   ]
                            )

                    else
                        invite model room
            , if guestDone then
                text ""

              else
                doneWriting
            , if writing == Nothing && not guestDone then
                addPerson room

              else
                text ""
            ]
        , div [ class "lobby-room" ]
            [ lobbyStatus stillWriting room
            , theftNews room
            , if room.isHost && ready then
                button [ class "primary start", id "start-game", onClick (Did StartGame) ] [ text "Start the game" ]

              else
                text ""
            , if guestDone then
                text ""

              else
                div [ class "commands" ] (List.map (teamPicks model room { bigPicture = False }) commands)
            , div [ class "tanks", Attr.attribute "data-count" (String.fromInt (List.length room.teamNames)) ]
                (List.indexedMap (\team -> tank model room { words = True, namedAbove = List.any (\boat -> boat.team == team && List.any (Tuple.first >> (==) PicksName) (jobsHere room boat)) commands } team) room.teamNames)
            , showOffHint canSteal room
            , if guestDone then
                doneWriting

              else
                text ""
            , if guestDone then
                addPerson room

              else
                text ""
            , if room.isHost then
                hostSetup model room stillWriting

              else
                text ""
            , if writing /= Nothing || guestDone then
                invite model room

              else
                text ""
            ]
        ]


addPerson : RoomView -> Html FrontendMsg
addPerson room =
    button [ class "quiet", id "add-person", onClick PressedAddPerson ]
        [ text
            (if List.isEmpty room.mine then
                "Add a player on this phone"

             else
                "Someone else sharing this phone?"
            )
        ]


{-| First in the lobby, because it decides whether there are words to write.
-}
gameSwitch : RoomView -> Html FrontendMsg
gameSwitch room =
    let
        choice key label mode =
            button
                [ classList [ ( "tab", True ), ( "chosen", room.mode == mode ) ]
                , id key
                , onClick (Did (ChooseMode mode))
                , Ui.pressed (room.mode == mode)
                ]
                [ text label ]
    in
    if room.isHost then
        div [ class "games" ]
            [ div [ class "tabs", Attr.attribute "role" "group", Attr.attribute "aria-label" "Which game" ]
                (List.map (\mode -> choice ("mode-" ++ Ui.gameKey mode) (Ui.gameName mode) mode) Ui.games)
            , p [] [ text (gameSummary room.mode) ]
            ]

    else
        text ""


gameSummary : Mode -> String
gameSummary mode =
    case mode of
        Fishbowl ->
            "Teams guess the same words three times."

        Things ->
            "Everyone answers a prompt. Guess who wrote what."

        DeepDown ->
            "One of you hides. One team dives. The other team shines the light."


{-| Nothing to write ahead of time and no teams, so people only need to get in.
-}
thingsLobby : FrontendModel -> RoomView -> Html FrontendMsg
thingsLobby model room =
    let
        people =
            List.length room.people

        ready =
            Game.canStartThings people

        guestIn =
            not room.isHost && not (List.isEmpty room.mine)
    in
    div [ classList [ ( "lobby", True ), ( "hosting", room.isHost && people > 0 ) ] ]
        [ gameSwitch room
        , div [ class "lobby-me" ]
            [ if guestIn then
                div [ class "phone-away" ]
                    [ div [ class "away-bowl" ] [ Bowl.view { level = 0.85, bubbles = 6, mostBubbles = 6, creatures = List.map Ui.look room.mine } ]
                    , h1 [] [ text "You're in" ]
                    , p [ class "lead" ] [ text ("We're playing Things. " ++ gameSummary Things) ]
                    , p [ class "lead" ] [ text "Keep your phone nearby. You'll write an answer each round." ]
                    ]

              else
                invite model room
            , addPerson room
            ]
        , div [ class "lobby-room" ]
            [ h2 [ class "status", id "status", Attr.attribute "aria-live" "polite" ]
                [ text
                    (if people == 0 then
                        "Nobody's in yet"

                     else if ready then
                        String.fromInt people ++ " people are in"

                     else
                        "Needs " ++ plural (Things.fewestPlayers - people) "more person" "more people"
                    )
                ]
            , if room.isHost && ready then
                button [ class "primary start", id "start-game", onClick (Did StartGame) ] [ text "Start the game" ]

              else
                text ""
            , div [ class "tank team-lagoon" ]
                [ if people == 0 then
                    p [] [ text "Nobody yet" ]

                  else
                    shoal { waitsForWords = False } room room.people
                ]
            , showOffHint False room
            , if guestIn then
                invite model room

              else
                text ""
            ]
        ]


{-| Teams, but nothing to write, so people only need to get in.
-}
deepLobby : FrontendModel -> RoomView -> Html FrontendMsg
deepLobby model room =
    let
        people =
            List.length room.people

        ready =
            Game.canStartDeep room.people

        guestIn =
            not room.isHost && not (List.isEmpty room.mine)

        size team =
            List.length (List.filter (\person -> person.team == team) room.people)

        alone =
            List.indexedMap (\team name -> ( size team, name )) room.teamNames
                |> List.filter (Tuple.first >> (==) 1)
                |> List.map Tuple.second

        status =
            if people == 0 then
                "Nobody's in yet"

            else if ready then
                String.fromInt people ++ " people are in"

            else if people < 4 then
                "Needs " ++ plural (4 - people) "more person" "more people"

            else
                case alone of
                    name :: _ ->
                        name ++ " needs one more"

                    [] ->
                        "Everybody's on one team"
    in
    div [ classList [ ( "lobby", True ), ( "hosting", room.isHost && people > 0 ) ] ]
        [ gameSwitch room
        , div [ class "lobby-me" ]
            [ if guestIn then
                div [ class "phone-away" ]
                    [ div [ class "away-bowl" ] [ Bowl.view { level = 0.85, bubbles = 6, mostBubbles = 6, creatures = List.map Ui.look room.mine } ]
                    , h1 [] [ text "You're in" ]
                    , p [ class "lead" ] [ text ("We're playing Deep Down. " ++ gameSummary DeepDown) ]
                    , p [ class "lead" ] [ text "Keep your phone nearby. Your team will dive from it." ]
                    ]

              else
                invite model room
            , addPerson room
            ]
        , div [ class "lobby-room" ]
            [ h2 [ class "status", id "status", Attr.attribute "aria-live" "polite" ] [ text status ]
            , if room.isHost && ready then
                button [ class "primary start", id "start-game", onClick (Did StartGame) ] [ text "Start Deep Down" ]

              else
                text ""
            , div [ class "tanks", Attr.attribute "data-count" (String.fromInt (List.length room.teamNames)) ]
                (List.indexedMap (tank model room { words = False, namedAbove = False }) room.teamNames)
            , showOffHint False room
            , if room.isHost then
                div [ class "setup" ]
                    [ stepper "first-to" "Points to win" room.firstTo ( 4, 30 ) SetFirstTo
                    , stepper "teams" "Teams" (List.length room.teamNames) ( 2, 4 ) SetTeamCount
                    , button [ class "secondary", id "shuffle-teams", onClick (Did ShuffleTeams) ] [ text "Shuffle teams" ]
                    ]

              else
                text ""
            , if guestIn then
                invite model room

              else
                text ""
            ]
        ]


lobbyStatus : List Person -> RoomView -> Html msg
lobbyStatus stillWriting room =
    h2 [ class "status", id "status", Attr.attribute "aria-live" "polite" ]
        [ text
            (if List.isEmpty room.people then
                "Nobody's in yet"

             else if List.isEmpty stillWriting then
                "Everyone's words are in"

             else
                "Waiting for " ++ listNames (List.map .name stillWriting)
            )
        ]


wordsForm : FrontendModel -> RoomView -> RoomView.Mine -> Int -> Html FrontendMsg
wordsForm model room mine writers =
    let
        words =
            wordsFor mine.id model

        written =
            List.filter (String.trim >> (/=) "") words |> List.length

        missing =
            room.wordsPerPlayer - written

        field index word =
            Html.input
                [ class "word-input"
                , id ("word-" ++ String.fromInt mine.id ++ "-" ++ String.fromInt index)
                , Attr.value word
                , onInput (TypedWord mine.id index)
                , Attr.maxlength 60
                , Attr.placeholder "Word or phrase"
                , Attr.autocomplete False
                , Attr.attribute "aria-label" ("Word " ++ String.fromInt (index + 1))
                , Attr.attribute "enterkeyhint" "next"
                ]
                []
    in
    Html.form [ class "words", id ("words-form-" ++ String.fromInt mine.id), onSubmit (Did (Finalize mine.id)) ]
        [ div [ class "words-bowl" ]
            [ Bowl.view
                { level = 0.25 + 0.55 * toFloat written / toFloat (max 1 room.wordsPerPlayer)
                , bubbles = written
                , mostBubbles = room.wordsPerPlayer
                , creatures = [ Ui.look mine ]
                }
            ]
        , div [ class "words-head" ]
            [ h1 []
                [ text
                    (if room.wordsPerPlayer == 1 then
                        mine.name ++ ", write a word"

                     else
                        mine.name ++ ", write " ++ String.fromInt room.wordsPerPlayer ++ " words"
                    )
                ]
            , robbery room mine "Finish your words to steal it back." |> Maybe.withDefault (text "")
            , if writers == 1 && List.length room.people > 1 then
                p [ class "nudge", id "nudge" ] [ text "You're the last one. The room is waiting!" ]

              else
                p [] [ text "People, places, phrases. You can change them until you drop them in." ]
            ]
        , div [ class "words-fields" ] (List.indexedMap field words)
        , div [ class "words-go" ]
            [ button [ class "primary", id ("finalize-" ++ String.fromInt mine.id), Attr.type_ "submit", disabled (missing > 0) ]
                [ text
                    (if missing > 0 then
                        String.fromInt missing ++ " more to write"

                     else if room.wordsPerPlayer == 1 then
                        "Drop it in the bowl"

                     else
                        "Drop them in the bowl"
                    )
                ]
            , if writers > 1 then
                p [ class "hint" ] [ text (plural (writers - 1) "other person is" "other people are" ++ " still writing") ]

              else
                text ""
            ]
        ]


invite : FrontendModel -> RoomView -> Html FrontendMsg
invite model room =
    let
        link =
            model.origin ++ "/" ++ room.code

        shownLink =
            link |> String.replace "https://" "" |> String.replace "http://" ""
    in
    div [ class "invite" ]
        [ case QRCode.fromString link of
            Ok code ->
                div [ class "qr", Attr.attribute "role" "img", Attr.attribute "aria-label" ("QR code for " ++ shownLink) ]
                    [ QRCode.toSvgWithoutQuietZone [] code ]

            Err _ ->
                text ""
        , div [ class "invite-words" ]
            [ h2 [] [ text "Scan to join" ]
            , p [ class "room-code", id "room-code" ] [ text room.code ]
            , p [ class "link" ] [ text shownLink ]
            , button [ class "secondary", id "share", onClick (PressedShare link) ]
                [ Icon.share
                , text
                    (if model.shared then
                        "Link ready to paste"

                     else
                        "Share the link"
                    )
                ]
            ]
        ]


showOffHint : Bool -> RoomView -> Html msg
showOffHint canSteal room =
    if List.isEmpty room.mine then
        text ""

    else
        p [ class "hint" ]
            [ text
                (if canSteal then
                    "Tap your creature to make it show off, or somebody else's to swap hats with them."

                 else
                    "Tap your creature to make it show off."
                )
            ]


{-| Whether anybody on this phone has something to decide about a team.
-}
jobsHere : RoomView -> RoomView.Boat -> List ( Job, PlayerId )
jobsHere room boat =
    [ ( PicksRide, boat.captain ), ( PicksColor, boat.painter ), ( PicksName, boat.namer ) ]
        |> List.filterMap (\( job, holder ) -> Maybe.map (Tuple.pair job) holder)
        |> List.filter (\( _, holder ) -> List.any (\mine -> mine.id == holder) room.mine)


jobsText : List Job -> String
jobsText jobs =
    if List.length jobs == 3 then
        "everything"

    else
        List.map
            (\job ->
                case job of
                    PicksRide ->
                        "the ride"

                    PicksColor ->
                        "the color"

                    PicksName ->
                        "the name"
            )
            jobs
            |> String.join " and "


{-| The early ones get to decide about their team, and everybody sees them change
their mind. `bigPicture` is for a phone in somebody's hand; the shared screen has
the real thing right below.
-}
teamPicks : FrontendModel -> RoomView -> { bigPicture : Bool } -> RoomView.Boat -> Html FrontendMsg
teamPicks model room { bigPicture } boat =
    let
        key =
            String.fromInt boat.team

        ( jobs, holders ) =
            List.unzip (jobsHere room boat)

        has job =
            List.member job jobs

        nameOf player =
            findPerson room player |> Maybe.map .name

        who =
            case ( List.length room.mine > 1, List.filter (\mine -> List.member mine.id holders) room.mine ) of
                ( True, [ one ] ) ->
                    one.name ++ " picks "

                ( True, several ) ->
                    listNames (List.map .name several) ++ " pick "

                _ ->
                    "You pick "

        why =
            if has PicksRide then
                "First on the team to finish."

            else if has PicksColor then
                (nameOf boat.captain |> Maybe.withDefault "Somebody") ++ " got the ride."

            else
                "The ride and the color are taken."

        section label content =
            if List.length jobs > 1 then
                div [ class "pick labelled" ] (h2 [] [ text label ] :: content)

            else
                div [ class "pick" ] content

        caption =
            if has PicksRide then
                Maybe.map (\ride -> ( Rides.name ride, Rides.line ride )) boat.ride

            else if has PicksColor then
                Just ( TeamColor.name boat.color, TeamColor.line boat.color )

            else
                Nothing
    in
    div [ classList [ ( "captain", True ), ( teamClass room boat.team, True ), ( "busy", List.length jobs > 1 ) ], id ("captain-" ++ key) ]
        [ div [ class "captain-words" ]
            [ h1 [] [ text (who ++ jobsText jobs) ]
            , p [] [ text why ]
            ]
        , case ( bigPicture, boat.ride ) of
            ( True, Just ride ) ->
                div [ class "captain-ride" ]
                    [ if has PicksName then
                        p [ class "captain-name" ] [ text (teamName room boat.team) ]

                      else
                        text ""
                    , Vessel.view ride (List.filter (\person -> person.team == boat.team && person.finalized) room.people |> List.map (Ui.look >> Vessel.seat))
                    , div [ class "sea" ]
                        (Vessel.wave
                            :: (case caption of
                                    Just ( title, line ) ->
                                        [ if has PicksName && title == teamName room boat.team then
                                            -- It's already at the top.
                                            text ""

                                          else
                                            h2 [] [ text title ]
                                        , p [] [ text line ]
                                        ]

                                    Nothing ->
                                        []
                               )
                        )
                    ]

            _ ->
                text ""
        , if has PicksRide then
            section "Ride" [ div [ class "rides" ] (List.map (rideChoice room boat) Rides.all) ]

          else
            text ""
        , if has PicksColor then
            section "Color" [ div [ class "colors" ] (List.map (colorChoice room boat) TeamColor.all) ]

          else
            text ""
        , if has PicksName then
            section "Name" (nameChoices model room boat)

          else
            text ""
        ]


rideChoice : RoomView -> RoomView.Boat -> Ride -> Html FrontendMsg
rideChoice room boat ride =
    teamChoice room
        { key = "pick-ride-" ++ String.fromInt boat.team ++ "-" ++ String.replace " " "" (Rides.name ride)
        , label = Rides.name ride
        , takenBy = List.filter (\other -> other.team /= boat.team && other.ride == Just ride) room.fleet |> List.head
        , chosen = boat.ride == Just ride
        , pick = PickRide boat.team ride
        , paint = ""
        }
        [ Vessel.view ride [] ]


{-| A color that's gone has the ride of the team that got it.
-}
colorChoice : RoomView -> RoomView.Boat -> TeamColor -> Html FrontendMsg
colorChoice room boat color =
    let
        takenBy =
            List.filter (\other -> other.team /= boat.team && other.color == color) room.fleet |> List.head
    in
    teamChoice room
        { key = "pick-color-" ++ String.fromInt boat.team ++ "-" ++ TeamColor.name color
        , label = TeamColor.name color
        , takenBy = takenBy
        , chosen = boat.color == color
        , pick = PickColor boat.team color
        , paint = TeamColor.class color
        }
        [ case takenBy of
            Just other ->
                case other.ride of
                    Just ride ->
                        Vessel.view ride []

                    Nothing ->
                        span [ class "taken" ] [ text "Taken" ]

            Nothing ->
                text ""
        ]


teamChoice : RoomView -> { key : String, label : String, takenBy : Maybe RoomView.Boat, chosen : Bool, pick : Action, paint : String } -> List (Html FrontendMsg) -> Html FrontendMsg
teamChoice room { key, label, takenBy, chosen, pick, paint } =
    button
        [ classList [ ( "choice", True ), ( "chosen", chosen ), ( paint, True ) ]
        , id key
        , onClick (Did pick)
        , disabled (takenBy /= Nothing)
        , Attr.attribute "aria-label"
            (case takenBy of
                Just other ->
                    label ++ ", taken by " ++ teamName room other.team

                Nothing ->
                    label
            )
        , Ui.pressed chosen
        ]


nameChoices : FrontendModel -> RoomView -> RoomView.Boat -> List (Html FrontendMsg)
nameChoices model room boat =
    let
        key =
            String.fromInt boat.team

        idea index name =
            button
                [ classList [ ( "chip", True ), ( "chosen", teamName room boat.team == name ) ]
                , id ("pick-name-" ++ key ++ "-" ++ String.fromInt index)
                , onClick (Did (RenameTeam boat.team name))
                , Ui.pressed (teamName room boat.team == name)
                ]
                [ text name ]

        typed =
            case model.renaming of
                Just renaming ->
                    if renaming.team == boat.team then
                        renaming.name

                    else
                        ""

                Nothing ->
                    ""
    in
    [ div [ class "chips" ] (Maybe.map Rides.names boat.ride |> Maybe.withDefault [] |> List.indexedMap idea)
    , Html.form [ class "name-form", id ("name-form-" ++ key), onSubmit PressedSaveTeamName ]
        [ Html.input
            [ id ("name-" ++ key)
            , Attr.value typed
            , onInput (PressedRenameTeam boat.team << String.left 20)
            , Attr.placeholder "Or write your own"
            , Attr.maxlength 20
            , Attr.autocomplete False
            , Attr.attribute "autocapitalize" "words"
            , Attr.attribute "enterkeyhint" "done"
            , Attr.attribute "aria-label" "Your own team name"
            ]
            []
        , if String.trim typed == "" then
            text ""

          else
            button [ class "round", id ("save-name-" ++ key), Attr.type_ "submit", Attr.attribute "aria-label" "Save the team name" ] [ Icon.check ]
        ]
    ]


{-| Which of this phone's people would take this person's hat, if anybody can.
On a shared phone it is whoever has gone longest without stealing.
-}
stealing : RoomView -> Person -> Maybe { thief : RoomView.Mine, hat : Hats.Hat }
stealing room victim =
    case ( room.mode, victim.hat ) of
        ( Fishbowl, Just hat ) ->
            if isMine room victim then
                Nothing

            else
                List.filter (\mine -> mine.finalized && mine.hat /= victim.hat) room.mine
                    |> List.sortBy .stoleAt
                    |> List.head
                    |> Maybe.map (\thief -> { thief = thief, hat = hat })

        _ ->
            Nothing


{-| Who took what. Somebody who was robbed hears about their own hat instead.
-}
theftNews : RoomView -> Html msg
theftNews room =
    let
        nameOf player =
            findPerson room (Just player) |> Maybe.map .name |> Maybe.withDefault "Somebody"

        grievances =
            List.filter .finalized room.mine
                |> List.filterMap (\mine -> robbery room mine "Go and steal it back.")

        news =
            case ( grievances, room.theft ) of
                ( [], Just theft ) ->
                    if List.any (\mine -> mine.id == theft.victim && not mine.finalized) room.mine then
                        -- It says so above the words they still have to write.
                        []

                    else
                        [ p [ class "news", id "theft" ]
                            [ text
                                ((if not room.isHost && List.map .id room.mine == [ theft.thief ] then
                                    "You"

                                  else
                                    nameOf theft.thief
                                 )
                                    ++ " took "
                                    ++ possessive (nameOf theft.victim)
                                    ++ " "
                                    ++ Hats.name theft.hat
                                )
                            ]
                        ]

                _ ->
                    grievances
    in
    Html.Keyed.node "div"
        [ class "theft", Attr.attribute "aria-live" "polite" ]
        (List.map (\item -> ( String.fromInt room.thefts, item )) (List.take 1 news))


robbery : RoomView -> RoomView.Mine -> String -> Maybe (Html msg)
robbery room mine advice =
    Maybe.map
        (\{ by, hat } ->
            p [ class "news", id ("robbed-" ++ String.fromInt mine.id) ]
                [ text
                    ((findPerson room (Just by) |> Maybe.map .name |> Maybe.withDefault "Somebody")
                        ++ " took "
                        ++ (if List.length room.mine > 1 then
                                possessive mine.name

                            else
                                "your"
                           )
                        ++ " "
                        ++ Hats.name hat
                        ++ ". "
                        ++ advice
                    )
                ]
        )
        mine.robbed


{-| With `namedAbove`, this phone is already being asked for the team's name.
Without `words` there is nothing to write, so nobody is waited for.
-}
tank : FrontendModel -> RoomView -> { words : Bool, namedAbove : Bool } -> Int -> String -> Html FrontendMsg
tank model room { words, namedAbove } team name =
    let
        mayRename =
            not namedAbove && (room.isHost || List.any (\person -> isMine room person) people)

        key =
            String.fromInt team

        heading =
            case model.renaming of
                Just renaming ->
                    if renaming.team == team && not namedAbove then
                        Html.form [ class "tank-rename", id ("team-form-" ++ key), onSubmit PressedSaveTeamName ]
                            [ Html.input
                                [ id ("team-name-" ++ key)
                                , Attr.value renaming.name
                                , onInput TypedTeamName
                                , Attr.maxlength 20
                                , Attr.autocomplete False
                                , Attr.attribute "autocapitalize" "words"
                                , Attr.attribute "enterkeyhint" "done"
                                , Attr.attribute "aria-label" "Team name"
                                ]
                                []
                            , button [ class "round", Attr.type_ "submit", Attr.attribute "aria-label" "Save the team name" ] [ Icon.check ]
                            ]

                    else
                        plainHeading

                Nothing ->
                    plainHeading

        plainHeading =
            div [ class "tank-head" ]
                [ h2 [] [ text name ]
                , if mayRename then
                    button
                        [ class "rename"
                        , id ("rename-" ++ key)
                        , onClick (PressedRenameTeam team name)
                        , Attr.attribute "aria-label" ("Rename " ++ name)
                        ]
                        [ Icon.pencil ]

                  else
                    text ""
                ]

        people =
            List.filter (\person -> person.team == team) room.people

        boat =
            List.filter (\one -> one.team == team) room.fleet |> List.head

        ( aboard, swimming ) =
            List.partition .finalized people

        dare which =
            case Maybe.map .upForGrabs boat |> Maybe.withDefault [] of
                [] ->
                    text ""

                jobs ->
                    p [ class "dare" ] [ text (which ++ " done picks " ++ jobsText jobs) ]
    in
    div [ class ("tank " ++ teamClass room team), id ("tank-" ++ key) ]
        (heading
            :: (case ( people, words, boat |> Maybe.andThen .ride ) of
                    ( [], _, _ ) ->
                        [ p [] [ text "Nobody yet" ] ]

                    ( _, False, _ ) ->
                        [ shoal { waitsForWords = False } room people ]

                    ( _, True, Just ride ) ->
                        [ div [ class "tank-ride" ]
                            -- A new key launches the new one.
                            [ Html.Keyed.node "div" [ class "launching" ] [ ( Rides.name ride, Vessel.view ride (List.map (lobbySeat room) aboard) ) ] ]
                        , div [ class "sea" ]
                            [ Vessel.wave
                            , p [ class "ride-name", id ("ride-" ++ key) ] [ Html.strong [] [ text (Rides.name ride) ], text (" " ++ Rides.line ride) ]
                            , Html.Keyed.node "div"
                                [ class "crew" ]
                                (List.map (\person -> ( String.fromInt person.id, sailor room boat person )) aboard)
                            , if List.isEmpty swimming then
                                text ""

                              else
                                shoal { waitsForWords = True } room swimming
                            , dare "Next one"
                            ]
                        ]

                    ( _, True, Nothing ) ->
                        [ shoal { waitsForWords = True } room people
                        , dare "First one"
                        ]
               )
        )


{-| Tapping a creature aboard does the same as tapping its name.
-}
lobbySeat : RoomView -> Person -> Vessel.Seat FrontendMsg
lobbySeat room person =
    { look = Ui.look person
    , shows = person.shows
    , moves =
        if person.hatIsNews then
            hatLands person

        else
            ""
    , tap =
        if isMine room person then
            Just (Did (ShowOff person.id))

        else
            stealing room person |> Maybe.map (\{ thief } -> Did (StealHat thief.id person.id))
    }


hatLands : Person -> String
hatLands person =
    "hat-lands-" ++ String.fromInt (modBy 2 person.hatMoves)


{-| Somebody aboard, by name, in the order they are sitting.
-}
sailor : RoomView -> Maybe RoomView.Boat -> Person -> Html FrontendMsg
sailor room boat person =
    let
        jobs =
            case boat of
                Just { captain, painter, namer } ->
                    [ ( PicksRide, captain ), ( PicksColor, painter ), ( PicksName, namer ) ]
                        |> List.filter (\( _, holder ) -> holder == Just person.id)
                        |> List.map Tuple.first

                Nothing ->
                    []
    in
    tappable room
        person
        [ class "sailor" ]
        [ span [ class "sailor-name" ]
            [ text person.name
            , span [ class "aboard", Attr.attribute "role" "img", Attr.attribute "aria-label" "words are in" ] [ Icon.check ]
            ]
        , case jobs of
            [] ->
                text ""

            _ ->
                span [ class "sailor-rank" ] [ text ("Picks " ++ jobsText jobs) ]
        , honours person
        , stealPill (stealing room person)
        ]


{-| Your own creature shows off, and somebody else's hands over its hat.
-}
tappable : RoomView -> Person -> List (Html.Attribute FrontendMsg) -> List (Html FrontendMsg) -> Html FrontendMsg
tappable room person looks =
    if isMine room person then
        button (looks ++ [ id ("show-off-" ++ String.fromInt person.id), onClick (Did (ShowOff person.id)) ])

    else
        case stealing room person of
            Just { thief, hat } ->
                button
                    (looks
                        ++ [ id ("steal-" ++ String.fromInt person.id)
                           , onClick (Did (StealHat thief.id person.id))
                           , Attr.attribute "aria-label" ("Steal " ++ possessive person.name ++ " " ++ Hats.name hat)
                           ]
                    )

            Nothing ->
                div looks


{-| What they have won in this room so far.
-}
honours : Person -> Html msg
honours person =
    case ( person.title, person.wins ) of
        ( Nothing, 0 ) ->
            text ""

        ( title, wins ) ->
            span [ class "honours" ]
                [ case title of
                    Just one ->
                        span [ class "swimmer-title" ] [ text (Titles.name one) ]

                    Nothing ->
                        text ""
                , if wins > 0 then
                    span [ class "swimmer-wins" ] [ text (plural wins "win" "wins") ]

                  else
                    text ""
                ]


stealPill : Maybe { thief : RoomView.Mine, hat : Hats.Hat } -> Html msg
stealPill target =
    case target of
        Just { thief } ->
            -- A new key fills it up again from empty.
            Html.Keyed.node "span"
                [ class "swimmer-steal" ]
                [ ( String.fromInt thief.stoleAt
                  , span [ classList [ ( "steal", True ), ( "resting", thief.stoleAt > 0 ) ] ] [ text "Steal" ]
                  )
                ]

        Nothing ->
            text ""


isMine : RoomView -> Person -> Bool
isMine room person =
    List.any (\mine -> mine.id == person.id) room.mine


shoal : { waitsForWords : Bool } -> RoomView -> List Person -> Html FrontendMsg
shoal options room people =
    Html.Keyed.node "div"
        [ class "shoal" ]
        (List.map (\person -> ( String.fromInt person.id, swimmer options room person )) people)


swimmer : { waitsForWords : Bool } -> RoomView -> Person -> Html FrontendMsg
swimmer { waitsForWords } room person =
    let
        looks =
            classList
                [ ( "swimmer", True )
                , ( "writing", waitsForWords && not person.finalized )
                , ( hatLands person, person.hatIsNews )
                ]
    in
    tappable room
        person
        [ looks ]
        [ div [ class "swimmer-bubble" ]
            [ -- A new key starts the movement from the top.
              Html.Keyed.node "div"
                [ classList [ ( "showing-off", person.shows > 0 ) ] ]
                [ ( String.fromInt person.shows, Creature.wearing person ) ]
            , if waitsForWords && person.finalized then
                span [ class "tick", Attr.attribute "aria-label" "words are in" ] [ Icon.check ]

              else
                text ""
            , case person.title of
                Just title ->
                    span [ class "swimmer-medal" ] [ Medal.view title ]

                Nothing ->
                    text ""
            ]
        , span [ class "swimmer-name" ] [ text person.name ]
        , honours person
        , stealPill (stealing room person)
        ]


hostSetup : FrontendModel -> RoomView -> List Person -> Html FrontendMsg
hostSetup model room stillWriting =
    let
        teams =
            List.length room.teamNames

        ready =
            List.isEmpty stillWriting && not (List.isEmpty room.people)
    in
    div [ class "setup" ]
        [ stepper "words" "Words each" room.wordsPerPlayer ( 1, 10 ) SetWordsPerPlayer
        , stepper "teams" "Teams" teams ( 2, 4 ) SetTeamCount
        , button [ class "secondary", id "shuffle-teams", onClick (Did ShuffleTeams) ] [ text "Shuffle teams" ]
        , if ready then
            text ""

          else if model.confirming == Just StartGame then
            confirmation "Start with only the words written so far?" "Start anyway" StartGame

          else
            button [ class "secondary", id "start-game", onClick (Asked StartGame) ] [ text "Start without waiting" ]
        , button
            [ class "toggle"
            , id "team-behind-starts"
            , onClick (Did (LetTeamBehindStart (not room.teamBehindStarts)))
            , Attr.attribute "role" "switch"
            , Attr.attribute "aria-checked"
                (if room.teamBehindStarts then
                    "true"

                 else
                    "false"
                )
            ]
            [ span [] [ text "Team behind starts each round" ], span [ class "knob" ] [] ]
        ]



-- GAME, ON EVERY PHONE THAT ISN'T GIVING CLUES


gameScreen : FrontendModel -> RoomView -> GameView -> Html FrontendMsg
gameScreen model room game =
    case ( model.recap, isSharedScreen model room ) of
        ( Just { from, about }, True ) ->
            RecapScreen.screen { passed = model.now - from } room game about

        ( Just { from, about }, False ) ->
            steadyScreen model room game (Recap.momentAfter (model.now - from) room about /= Recap.WalkingUp)

        ( Nothing, _ ) ->
            steadyScreen model room game False


{-| While the shared screen is still telling the score, the other phones don't
give it away.
-}
steadyScreen : FrontendModel -> RoomView -> GameView -> Bool -> Html FrontendMsg
steadyScreen model room game hush =
    case game.moment of
        Guessing turn ->
            if Quiet.isQuiet model room then
                Quiet.guessing room turn

            else
                displayScreen model room game turn

        BetweenTurns ->
            betweenScreen room game hush Nothing

        GettingReady turn ->
            betweenScreen room game hush (Just turn)

        BetweenRounds turn ->
            betweenScreen room game hush (Just turn)

        SettlingTheLastDare ->
            lastDareScreen room game hush

        GameOver ->
            overScreen model room game


{-| Read from across the room: seconds, words got this turn, words left, and
nothing else.
-}
displayScreen : FrontendModel -> RoomView -> GameView -> TurnView -> Html FrontendMsg
displayScreen model room game turn =
    let
        left =
            msLeft model turn.clock

        paused =
            isPaused turn.clock

        -- A new number is a new key, so it lands with a small bounce.
        count key number label =
            div [ class "display-tally" ]
                [ Html.Keyed.node "span"
                    [ class "display-count", id key ]
                    [ ( String.fromInt number, span [ class "landed" ] [ text (String.fromInt number) ] ) ]
                , span [] [ text label ]
                ]
    in
    div [ classList [ ( "display", True ), ( teamClass room turn.team, True ), ( "hurry", left <= 10000 && not paused ) ] ]
        [ water left
        , div [ class "display-numbers" ]
            [ bigSeconds left
            , div [ class "display-words" ]
                [ count "words-guessed" (guessedBy turn.team game) "guessed"
                , count "words-left"
                    game.wordsLeft
                    (if game.wordsLeft == 1 then
                        "word left"

                     else
                        "words left"
                    )
                ]
            , dareInPlay room game
            ]
        , if paused then
            p [ class "display-paused" ] [ text "Paused" ]

          else
            text ""
        , div [ class "display-bowl", id "team-bowl" ]
            [ Bowl.withTeam (findPerson room turn.player |> Maybe.map Ui.look |> Maybe.withDefault (Hats.own 0))
                { level = toFloat left / toFloat Game.turnLengthMs
                , bubbles = game.wordsLeft
                , mostBubbles = game.wordsTotal
                , creatures =
                    List.filter (\person -> person.team == turn.team && Just person.id /= turn.player) room.people
                        |> List.map Ui.look
                }
            ]
        ]


{-| How many words a team got in the turn being played, or the last one.
-}
guessedBy : TeamId -> GameView -> Int
guessedBy team game =
    List.filter (\score -> score.team == team) game.scores |> List.map (\score -> score.gained - score.fromDares) |> List.sum


{-| The team's colour fills the whole screen and drains away with the clock.
-}
water : Int -> Html msg
water left =
    let
        gone =
            1 - clamp 0 1 (toFloat left / toFloat Game.turnLengthMs)
    in
    div [ class "drain", id "water", Attr.style "transform" ("translateY(" ++ String.fromFloat (gone * 100) ++ "%)") ] []


seconds : Int -> String
seconds ms =
    String.fromInt (wholeSeconds ms)


wholeSeconds : Int -> Int
wholeSeconds ms =
    ceiling (toFloat ms / 1000)


{-| Each second is a new element, so the pulse of the last ten starts exactly
when the digits change.
-}
bigSeconds : Int -> Html msg
bigSeconds left =
    Html.Keyed.node "div"
        [ class "seconds", id "seconds", Attr.attribute "role" "timer" ]
        [ ( seconds left, span [ class "second" ] [ text (seconds left) ] ) ]


isPaused : Clock -> Bool
isPaused clock =
    case clock of
        Paused _ ->
            True

        Running _ ->
            False


{-| Made for a laptop across the room: who's up, the scores, and little else.
-}
betweenScreen : RoomView -> GameView -> Bool -> Maybe TurnView -> Html FrontendMsg
betweenScreen room game hush claimed =
    let
        player =
            case claimed of
                Just turn ->
                    findPerson room turn.player

                Nothing ->
                    findPerson room game.suggested

        name =
            Maybe.map .name player |> Maybe.withDefault (teamName room game.upTeam)

        keepsGoing =
            case game.moment of
                BetweenRounds _ ->
                    True

                _ ->
                    False

        -- Nobody needs the rule again until it changes.
        newRound =
            keepsGoing || Maybe.map .sameRound game.last /= Just True

        time =
            case claimed of
                Just turn ->
                    Game.remainingMs 0 turn.clock

                Nothing ->
                    game.nextTurnMs
    in
    div [ classList [ ( "between turns", True ), ( "new-round", newRound ) ] ]
        [ div [ class ("up-next " ++ teamClass room game.upTeam), id "up-next" ]
            [ div [ class "up-round" ]
                [ h2 [] [ text ("Round " ++ String.fromInt game.round ++ ": " ++ roundTitle game.round) ]
                , if newRound then
                    p [] [ text (roundRule game.round) ]

                  else
                    text ""
                ]
            , Turns.roster room { label = "Who's giving clues", pick = PickClueGiver, open = claimed == Nothing } game.upTeam player
            , h1 [ class ("up-name " ++ Turns.nameSize name), id "up-name" ]
                [ text
                    (if keepsGoing then
                        name ++ " keeps going"

                     else if claimed /= Nothing then
                        name ++ " is starting"

                     else
                        name ++ " is up"
                    )
                ]
            , p [ class "up-team" ]
                [ text
                    (teamName room game.upTeam
                        ++ " guesses, "
                        ++ (if time == Game.turnLengthMs then
                                ""

                            else
                                seconds time ++ " seconds, "
                           )
                        ++ plural game.wordsLeft "word" "words"
                        ++ " left"
                    )
                ]
            , if keepsGoing then
                text ""

              else if claimed /= Nothing then
                button [ class "secondary", id "claim-clues", onClick (Did ClaimClues) ] [ text "Start here instead" ]

              else
                startTurn room player
            ]
        , div [ class "between-side" ]
            [ raceUnless hush room game
            , case game.last of
                Just last ->
                    if hush && not last.canFix then
                        text ""

                    else
                        lastTurn room game last

                Nothing ->
                    text ""
            , case ( game.toJudge, game.dares ) of
                ( Just dare, _ ) ->
                    judge room dare

                ( Nothing, Just table ) ->
                    dareTable room player table

                ( Nothing, Nothing ) ->
                    text ""
            ]
        ]


{-| The last word is out, but the last dare isn't settled, so nobody has won yet.
-}
lastDareScreen : RoomView -> GameView -> Bool -> Html FrontendMsg
lastDareScreen room game hush =
    div [ class "between turns" ]
        [ div [ class "up-next team-wait", id "last-dare" ]
            [ h1 [] [ text "The bowl's empty, but it isn't over" ]
            , case game.toJudge of
                Just dare ->
                    judge room dare

                Nothing ->
                    text ""
            ]
        , div [ class "between-side" ] [ raceUnless hush room game ]
        ]


{-| The team that's waiting picks a dare and says what it's worth. One tap makes
the offer, and any phone on the team can change it until the turn is started.
The team that's up only sees it once there is one.
-}
dareTable : RoomView -> Maybe Person -> RoomView.DareTable -> Html FrontendMsg
dareTable room player table =
    let
        who =
            Maybe.map .name player |> Maybe.withDefault "them"

        from =
            teamName room table.from

        card index dare =
            let
                chosen =
                    Maybe.map .text table.offer == Just dare
            in
            button
                [ classList [ ( "dare-card", True ), ( "chosen", chosen ) ]
                , id ("dare-" ++ String.fromInt index)
                , Ui.pressed chosen
                , onClick
                    (Did
                        (if chosen then
                            WithdrawDare

                         else
                            OfferDare dare (Maybe.map .points table.offer |> Maybe.withDefault 2)
                        )
                    )
                ]
                [ text dare ]

        price offer points =
            button
                [ classList [ ( "dare-price", True ), ( "chosen", points == offer.points ) ]
                , id ("dare-points-" ++ String.fromInt points)
                , Ui.pressed (points == offer.points)
                , Attr.attribute "aria-label" (plural points "point" "points")
                , onClick (Did (OfferDare offer.text points))
                ]
                [ text ("+" ++ String.fromInt points) ]
    in
    case ( table.mayOffer, table.offer ) of
        ( True, offer ) ->
            div [ class ("dare " ++ teamClass room table.from), id "dare" ]
                [ div [ class "dare-top" ]
                    [ h2 []
                        [ text
                            (if offer == Nothing then
                                from ++ ", dare " ++ who ++ "?"

                             else
                                from ++ " dares " ++ who
                            )
                        ]
                    , case offer of
                        Just made ->
                            div [ class "dare-prices", Attr.attribute "role" "group", Attr.attribute "aria-label" "What it's worth" ]
                                (List.map (price made) (List.range 1 Dares.mostPoints))

                        Nothing ->
                            text ""
                    ]
                , div [ class "dare-cards" ] (List.indexedMap card table.options)
                ]

        ( False, Just offer ) ->
            div [ class ("dare " ++ teamClass room table.from), id "dare" ]
                [ h2 [] [ text (from ++ " dares " ++ who ++ " for " ++ plural offer.points "point" "points") ]
                , p [ class "dare-text" ] [ text offer.text ]
                ]

        ( False, Nothing ) ->
            text ""


pointWord : Int -> String
pointWord points =
    if points == 1 then
        "point"

    else
        "points"


{-| Whoever is nearest answers for the room. If nobody does, starting the next
turn counts as a yes.
-}
judge : RoomView -> RoomView.Dare -> Html FrontendMsg
judge room dare =
    let
        answer key label kept team =
            button [ class "secondary", id key, onClick (Did (JudgeDare kept)) ]
                [ text (label ++ ", " ++ String.fromInt dare.points ++ " to " ++ teamName room team) ]
    in
    div [ class ("dare verdict " ++ teamClass room dare.team), id "judge" ]
        [ div [ class "verdict-question" ]
            [ h2 [] [ text ("Did " ++ dareWho room dare ++ " do it?") ]
            , p [] [ text ("“" ++ dare.text ++ "”") ]
            ]
        , div [ class "verdict-answers" ]
            [ answer "dare-kept" "Yes" True dare.team
            , answer "dare-broken" "No" False dare.from
            ]
        , p [ class "dare-rule" ] [ text "Still arguing? Then it's a yes." ]
        ]


dareWho : RoomView -> RoomView.Dare -> String
dareWho room dare =
    findPerson room dare.player |> Maybe.map .name |> Maybe.withDefault (teamName room dare.team)


{-| So that everybody knows what to listen out for.
-}
dareInPlay : RoomView -> GameView -> Html msg
dareInPlay room game =
    case game.dareInPlay of
        Just dare ->
            p [ class "dare-in-play", id "dare-in-play" ]
                [ span [] [ text dare.text ]
                , span [ class "dare-worth" ] [ text (plural dare.points "point" "points") ]
                ]

        Nothing ->
            text ""


{-| The words show up on whichever phone starts the turn, so the big button is
on the phone of the person who's up. Any other phone still can, in case theirs
is out of reach.
-}
startTurn : RoomView -> Maybe Person -> Html FrontendMsg
startTurn room player =
    let
        here =
            Maybe.map (isMine room) player |> Maybe.withDefault False

        big label =
            button [ class "primary go", id "claim-clues", onClick (Did ClaimClues) ]
                [ span [] [ text label ]
                , span [ class "under" ] [ text "The words will show here" ]
                ]
    in
    case player of
        Just person ->
            if here && List.length room.mine == 1 then
                big "Start my turn"

            else if here || not person.here then
                big ("Start " ++ possessive person.name ++ " turn")

            else
                div [ class "start-where" ]
                    [ p [ id "start-where" ] [ text (person.name ++ ", start on your phone") ]
                    , button [ class "quiet", id "claim-clues", onClick (Did ClaimClues) ] [ text "Or start here" ]
                    ]

        Nothing ->
            big "Start the turn"


raceUnless : Bool -> RoomView -> GameView -> Html msg
raceUnless hush room game =
    if hush then
        h2 [ class "headline", id "look-up" ] [ text "Look up. The race is on" ]

    else
        race Nothing room game


race : Maybe Int -> RoomView -> GameView -> Html msg
race counted room game =
    let
        standing =
            List.map (\score -> { name = teamName room score.team, total = score.total, gained = score.gained, up = score.team == game.upTeam, ledBefore = score.ledBefore }) game.scores
                |> Standing.headline { wordsLeft = game.wordsLeft, later = (3 - game.round) * game.wordsTotal }

        isOver =
            game.moment == GameOver

        headline =
            if isOver then
                Nothing

            else
                case ( standing, Race.quietLine (List.map .total game.scores) ) of
                    ( Just line, _ ) ->
                        Just (h2 [ class "headline", id "standing" ] [ text line ])

                    ( Nothing, Just line ) ->
                        Just (h2 [ class "headline" ] [ text line ])

                    ( Nothing, Nothing ) ->
                        Nothing

        breakdown score =
            List.indexedMap (\i points -> "Round " ++ String.fromInt (i + 1) ++ ": " ++ String.fromInt points) (List.take game.round score.rounds)
                ++ (if score.dares == 0 then
                        []

                    else
                        [ "Dares: " ++ String.fromInt score.dares ]
                   )
                ++ (if score.corrections == 0 then
                        []

                    else if score.corrections > 0 then
                        [ "Fixes: +" ++ String.fromInt score.corrections ]

                    else
                        [ "Fixes: " ++ String.fromInt score.corrections ]
                   )
    in
    Turns.race
        { counted = counted
        , isOver = isOver
        , along = Race.along { points = 3 * game.wordsTotal, teams = List.length game.scores }
        , headline = headline
        }
        room
        (List.map (\score -> { team = score.team, total = score.total, gained = score.gained, notes = breakdown score }) game.scores)


{-| How the points went, and what was worth saying about it.
-}
teamStory : RoomView -> GameView -> Html msg
teamStory room game =
    if List.any (\score -> score.total /= 0) game.scores then
        div [ class "story", id "story" ]
            [ Graph.view (teamClass room) game.history
            , Html.ul [] (Story.notes room.teamNames game.history |> List.map (\note -> Html.li [] [ text note ]))
            ]

    else
        text ""


lastTurn : RoomView -> GameView -> LastTurnView -> Html FrontendMsg
lastTurn room game last =
    let
        who =
            findPerson room last.player |> Maybe.map .name |> Maybe.withDefault (teamName room last.team)

        word index guess =
            button
                [ class "caught"
                , id ("take-back-" ++ String.fromInt index)
                , onClick (Did (TakeBack guess.id))
                , Attr.attribute "aria-label" ("Put back " ++ guess.text)
                ]
                [ text guess.text, Icon.close ]
    in
    div [ class "last-turn", id "last-turn" ]
        [ div [ class "last-news" ]
            [ case last.remark of
                Just { title } ->
                    div [ class "last-medal" ] [ Medal.view title ]

                Nothing ->
                    text ""
            , div []
                [ h2 []
                    [ text
                        (who
                            ++ " got "
                            ++ plural (List.length last.guessed) "word" "words"
                            ++ (if List.any (\score -> score.team == last.team && score.gained - score.fromDares > List.length last.guessed) game.scores then
                                    -- The rest were before the bowl filled up again.
                                    " this round"

                                else
                                    ""
                               )
                        )
                    ]
                , case last.remark of
                    Just { title, count } ->
                        p [ id "remark" ] [ text (Titles.remark { count = count } title) ]

                    Nothing ->
                        text ""
                , case game.judged of
                    Just { dare, kept } ->
                        p [ id "dare-result" ]
                            [ text
                                (dareWho room dare
                                    ++ (if kept then
                                            " kept it up: "

                                        else
                                            " slipped: "
                                       )
                                    ++ plural dare.points "point" "points"
                                    ++ " to "
                                    ++ teamName room
                                        (if kept then
                                            dare.team

                                         else
                                            dare.from
                                        )
                                )
                            ]

                    Nothing ->
                        text ""
                ]
            ]
        , if last.canFix && last.wordInPlay && last.sameRound then
            button [ class "small", id "count-in-play", onClick (Did CountInPlay) ] [ text "Got one more at the buzzer" ]

          else
            text ""

        -- It's a memory game, so nobody sees the words unless they ask.
        , if last.canFix && last.sameRound && not (List.isEmpty last.guessed) then
            Html.details [ class "fix-words", id "fix-words" ]
                [ Html.summary [ class "small" ] [ text "Fix a mistake" ]
                , p [] [ text "Tap a word to put it back in the bowl." ]
                , div [ class "caught-list" ] (List.indexedMap word last.guessed)
                ]

          else
            text ""
        ]


overScreen : FrontendModel -> RoomView -> GameView -> Html FrontendMsg
overScreen model room game =
    let
        best =
            List.map .total game.scores |> List.maximum |> Maybe.withDefault 0

        winners =
            List.filter (\score -> score.total == best) game.scores

        ( title, tint ) =
            case winners of
                [ winner ] ->
                    ( teamName room winner.team ++ " wins", teamClass room winner.team )

                _ ->
                    ( "It's a tie", "team-none" )

        creatures =
            List.filter (\person -> List.any (\winner -> winner.team == person.team) winners) room.people
                |> List.map Ui.look
                |> List.take 5
    in
    Finale.screen model
        room
        { best = best
        , title = title
        , tint = tint
        , creatures = creatures
        , next =
            if room.isHost then
                button [ class "primary", id "play-again", onClick (Did PlayAgain) ] [ text "Play again with new words" ]
                    :: Ui.switchButtons room

            else
                []
        , scores = \counted -> race counted room game
        , story = teamStory room game
        }



-- GIVING CLUES


readyScreen : RoomView -> GameView -> TurnView -> Html FrontendMsg
readyScreen room game turn =
    let
        player =
            findPerson room turn.player

        time =
            seconds (Game.remainingMs 0 turn.clock) ++ " seconds"
    in
    div [ class ("ready " ++ teamClass room turn.team) ]
        [ div [ class "ready-words" ]
            [ h2 [] [ text ("Round " ++ String.fromInt game.round ++ ": " ++ roundTitle game.round) ]
            , p [ class "lead" ] [ text (roundRule game.round) ]
            ]
        , div [ class "ready-who" ]
            [ Turns.roster room { label = "Who's giving clues", pick = PickClueGiver, open = True } turn.team player
            , h1 [ class "ready-name" ] [ text ((Maybe.map .name player |> Maybe.withDefault (teamName room turn.team)) ++ ", you're up") ]
            ]
        , div [ class "ready-go" ]
            [ case game.dares |> Maybe.andThen (\table -> Maybe.map (Tuple.pair table.from) table.offer) of
                Just ( from, offer ) ->
                    div [ class "ready-dare" ]
                        [ div [ class ("dare " ++ teamClass room from), id "dare" ]
                            [ h2 [] [ text (teamName room from ++ " dares you") ]
                            , p [ class "dare-text" ] [ text offer.text ]
                            , p [ class "dare-rule" ] [ text ("Slip up and " ++ teamName room from ++ " gets the " ++ pointWord offer.points ++ ".") ]
                            ]
                        , button [ class "primary giant", id "take-dare", onClick (Did TakeDare) ]
                            [ span [] [ text ("Take it for " ++ plural offer.points "point" "points") ]
                            , span [ class "under" ] [ text (time ++ ", starting now") ]
                            ]
                        , button [ class "secondary", id "start-clock", onClick (Did StartClock) ] [ text "Start without it" ]
                        ]

                Nothing ->
                    button [ class "primary giant", id "start-clock", onClick (Did StartClock) ]
                        [ span [] [ text "Show the first word" ]
                        , span [ class "under" ] [ text (time ++ " on the clock") ]
                        ]
            , button [ class "quiet", id "release-clues", onClick (Did ReleaseClues) ] [ text "Not this phone" ]
            ]
        ]


readyCreature : RoomView -> TurnView -> Html msg
readyCreature room turn =
    case findPerson room turn.player of
        Just person ->
            div [ class "ready-creature" ] [ div [ class "bob" ] [ Creature.wearing person ] ]

        Nothing ->
            text ""


nextRoundScreen : FrontendModel -> RoomView -> GameView -> TurnView -> Html FrontendMsg
nextRoundScreen model room game turn =
    div [ class ("ready " ++ teamClass room turn.team) ]
        [ div [ class "ready-words" ]
            [ h1 [] [ text "You emptied the bowl!" ] ]
        , div [ class "ready-who" ]
            [ h2 [] [ text ("Round " ++ String.fromInt game.round ++ ": " ++ roundTitle game.round) ]
            , p [ class "lead" ] [ text (roundRule game.round) ]
            , p [ class "lead" ] [ text ("Every word is back in, and " ++ (findPerson room turn.player |> Maybe.map .name |> Maybe.withDefault "you") ++ " keeps the clock.") ]
            , readyCreature room turn
            ]
        , div [ class "ready-go" ]
            [ button [ class "primary giant", id "start-clock", onClick (Did StartClock) ]
                [ span [] [ text ("Start round " ++ String.fromInt game.round) ]
                , span [ class "under" ] [ text (seconds (msLeft model turn.clock) ++ " seconds left") ]
                ]
            , if turn.canUndoGuess then
                button [ class "quiet", id "undo-guess", onClick (Did UndoGuess) ] [ Icon.back, text "Undo the last word" ]

              else
                text ""
            ]
        ]


clueScreen : FrontendModel -> RoomView -> GameView -> TurnView -> Html FrontendMsg
clueScreen model room game turn =
    let
        left =
            msLeft model turn.clock

        paused =
            isPaused turn.clock

        word =
            -- Gone the moment time is up, without waiting for the server.
            if left > 0 then
                turn.word

            else
                Nothing
    in
    div [ classList [ ( "clue", True ), ( teamClass room turn.team, True ), ( "hurry", left <= 10000 && not paused ) ] ]
        [ water left
        , div [ class "clue-top" ]
            [ bigSeconds left
            , div [ class "clue-count" ]
                [ span [ class "display-count", id "words-left" ] [ text (String.fromInt game.wordsLeft) ]
                , span []
                    [ text
                        (if game.wordsLeft == 1 then
                            "word left"

                         else
                            "words left"
                        )
                    ]
                ]
            , dareInPlay room game
            ]
        , div [ class "clue-middle" ]
            [ if paused then
                div [ class "clue-paused" ]
                    [ h1 [] [ text "Paused" ]
                    , if left > 0 then
                        button [ class "primary", id "resume", onClick (Did Resume) ] [ Icon.play, text "Keep going" ]

                      else
                        p [ class "lead" ] [ text "The host needs to add time first." ]
                    ]

              else
                case word of
                    Just current ->
                        Html.Keyed.node "div"
                            [ class "word-holder" ]
                            [ ( String.fromInt current.id ++ "-" ++ String.fromInt game.wordsLeft
                              , div [ class ("word " ++ wordSize current.text), id "word" ] [ text current.text ]
                              )
                            ]

                    Nothing ->
                        h1 [ class "times-up" ] [ text "Time's up!" ]
            ]
        , div [ class "clue-small" ]
            (if word == Nothing then
                []

             else
                [ if turn.canUndoGuess then
                    button [ class "small", id "undo-guess", onClick (Did UndoGuess) ] [ Icon.back, text "Undo" ]

                  else
                    text ""
                , button [ class "small", id "pause", onClick (Did Pause) ] [ Icon.pause, text "Pause" ]
                ]
            )
        , div [ class "clue-buttons" ]
            (case word of
                Just current ->
                    [ button [ class "secondary skip", id "skip", disabled (game.wordsLeft < 2), onClick (Did (Skip current.id)) ]
                        [ Icon.skip
                        , text
                            (if game.wordsLeft < 2 then
                                "Last one"

                             else
                                "Skip"
                            )
                        ]
                    , button [ class "primary got-it", id "got-it", onClick (Did (Guessed current.id)) ] [ Icon.check, text "Got it" ]
                    ]

                Nothing ->
                    []
            )
        ]


wordSize : String -> String
wordSize word =
    let
        longest =
            String.words word |> List.map String.length |> List.maximum |> Maybe.withDefault 0
    in
    if longest > 18 then
        "endless"

    else if String.length word > 26 || longest > 13 then
        "long"

    else if String.length word > 13 || longest > 9 then
        "medium"

    else
        "short"



-- HOST CONTROLS


hostPanel : FrontendModel -> RoomView -> Html FrontendMsg
hostPanel model room =
    let
        tab key label which =
            button
                [ classList [ ( "tab", True ), ( "chosen", shown == which ) ]
                , id key
                , onClick (PickedHostTab which)
                , Attr.attribute "aria-pressed"
                    (if shown == which then
                        "true"

                     else
                        "false"
                    )
                ]
                [ text label ]

        inLobby =
            RoomView.inLobby room

        shown =
            if inLobby then
                PeopleTab

            else
                model.hostTab
    in
    Html.node "aside"
        [ class "host", Attr.attribute "aria-label" "Host controls" ]
        [ div [ class "host-top" ]
            [ if inLobby then
                h2 [] [ text "People" ]

              else
                div [ class "tabs" ] [ tab "tab-now" "Now" NowTab, tab "tab-people" "People" PeopleTab, tab "tab-game" "Game" GameTab ]
            , button [ class "round", id "host-close", onClick PressedHost, Attr.attribute "aria-label" "Close host controls" ] [ Icon.close ]
            ]
        , case ( shown, room.game, room.things ) of
            ( NowTab, Just game, _ ) ->
                hostNow model room game

            ( GameTab, Just game, _ ) ->
                div [ class "host-body" ] (hostGame room game :: startOver model room)

            ( NowTab, _, Just things ) ->
                ThingsScreens.hostNow model room things

            ( GameTab, _, Just things ) ->
                div [ class "host-body" ] (ThingsScreens.hostGame model things :: startOver model room)

            _ ->
                case ( shown, room.deep ) of
                    ( NowTab, Just deep ) ->
                        DeepScreens.hostNow model room deep

                    ( GameTab, Just deep ) ->
                        div [ class "host-body" ] (DeepScreens.hostGame room deep :: startOver model room)

                    _ ->
                        hostPeople model room
        ]


hostNow : FrontendModel -> RoomView -> GameView -> Html FrontendMsg
hostNow model room game =
    let
        turn =
            case game.moment of
                Guessing t ->
                    Just t

                GettingReady t ->
                    Just t

                BetweenRounds t ->
                    Just t

                _ ->
                    Nothing

        guessing =
            case game.moment of
                Guessing _ ->
                    True

                _ ->
                    False

        time =
            Maybe.map (.clock >> msLeft model) turn |> Maybe.withDefault game.nextTurnMs
    in
    div [ class "host-body" ]
        [ if game.moment == GameOver || game.moment == SettlingTheLastDare then
            text ""

          else
            div [ class "host-group" ]
                [ div [ class "stepper wide" ]
                    [ button [ class "round", id "time-minus", onClick (Did (AdjustTime -10000)), Attr.attribute "aria-label" "Take away 10 seconds" ] [ Icon.minus ]
                    , div [ class "stepper-words" ]
                        [ span [ class "stepper-value" ] [ text (seconds time) ]
                        , span []
                            [ text
                                (if turn == Nothing then
                                    "seconds next turn"

                                 else
                                    "seconds left"
                                )
                            ]
                        ]
                    , button [ class "round", id "time-plus", onClick (Did (AdjustTime 10000)), Attr.attribute "aria-label" "Add 10 seconds" ] [ Icon.plus ]
                    ]
                , case ( guessing, turn ) of
                    ( True, Just t ) ->
                        if isPaused t.clock then
                            button [ class "primary", id "host-resume", disabled (time <= 0), onClick (Did Resume) ] [ Icon.play, text "Keep going" ]

                        else
                            button [ class "primary", id "host-pause", onClick (Did Pause) ] [ Icon.pause, text "Pause" ]

                    _ ->
                        text ""
                , case turn of
                    Just t ->
                        div [ class "host-pair" ]
                            [ button [ class "secondary", id "end-turn", onClick (Did EndTurn) ] [ text "End turn" ]
                            , if t.mine then
                                text ""

                              else
                                button [ class "secondary", id "take-clues", onClick (Did ClaimClues) ] [ text "Give clues here" ]
                            ]

                    Nothing ->
                        case game.last of
                            Just last ->
                                if last.sameRound then
                                    button [ class "secondary", id "reopen-turn", onClick (Did ReopenTurn) ] [ text "Reopen the last turn" ]

                                else
                                    text ""

                            Nothing ->
                                text ""
                ]
        , if game.moment == BetweenTurns then
            div [ class "host-group" ]
                [ h2 [] [ text "Who's up" ]
                , div [ class "chips" ]
                    (List.indexedMap
                        (\team name ->
                            button
                                [ classList [ ( "chip", True ), ( teamClass room team, True ), ( "chosen", team == game.upTeam ) ]
                                , id ("up-team-" ++ String.fromInt team)
                                , onClick (Did (SetUpTeam team))
                                ]
                                [ text name ]
                        )
                        room.teamNames
                    )
                ]

          else
            text ""
        , div [ class "host-group" ]
            (h2 [] [ text "Points" ]
                :: List.map
                    (\score ->
                        let
                            key =
                                String.fromInt score.team
                        in
                        div [ class ("points " ++ teamClass room score.team) ]
                            [ span [] [ text (teamName room score.team) ]
                            , button [ class "round", id ("points-minus-" ++ key), onClick (Did (AdjustScore score.team -1)), Attr.attribute "aria-label" ("Take a point from " ++ teamName room score.team) ] [ Icon.minus ]
                            , span [ class "points-total" ] [ text (String.fromInt score.total) ]
                            , button [ class "round", id ("points-plus-" ++ key), onClick (Did (AdjustScore score.team 1)), Attr.attribute "aria-label" ("Give a point to " ++ teamName room score.team) ] [ Icon.plus ]
                            ]
                    )
                    game.scores
            )
        , button [ class "secondary", id "undo", disabled (not room.canUndo), onClick (Did Undo) ] [ Icon.back, text "Undo the last thing" ]
        ]


hostPeople : FrontendModel -> RoomView -> Html FrontendMsg
hostPeople model room =
    let
        inLobby =
            RoomView.inLobby room

        teams =
            room.mode /= Things

        row person =
            let
                open =
                    model.editing == Just person.id
            in
            div [ classList [ ( "person", True ), ( "open", open ) ] ]
                [ button
                    [ class "person-row"
                    , id ("person-" ++ String.fromInt person.id)
                    , onClick (PressedPerson person.id)
                    , Attr.attribute "aria-expanded"
                        (if open then
                            "true"

                         else
                            "false"
                        )
                    ]
                    [ span
                        [ class
                            ("person-creature "
                                ++ (if teams then
                                        teamClass room person.team

                                    else
                                        "team-lagoon"
                                   )
                            )
                        ]
                        [ Creature.wearing person ]
                    , span [ class "person-name" ] [ text person.name ]
                    , span [ class "person-note" ]
                        [ text
                            (if person.isHost then
                                "Host"

                             else if not teams then
                                ""

                             else if inLobby && room.mode == Fishbowl && not person.finalized then
                                "Writing"

                             else
                                teamName room person.team
                            )
                        ]
                    ]
                , if open then
                    div [ class "person-actions" ]
                        [ if teams then
                            div [ class "chips" ]
                                (List.indexedMap
                                    (\team name ->
                                        button
                                            [ classList [ ( "chip", True ), ( teamClass room team, True ), ( "chosen", team == person.team ) ]
                                            , id ("move-" ++ String.fromInt person.id ++ "-" ++ String.fromInt team)
                                            , onClick (Did (MovePlayer person.id team))
                                            ]
                                            [ text name ]
                                    )
                                    room.teamNames
                                )

                          else
                            text ""
                        , if model.confirming == Just (RemovePlayer person.id) then
                            confirmation ("Remove " ++ person.name ++ " from the room?") "Remove" (RemovePlayer person.id)

                          else
                            div [ class "host-pair" ]
                                [ if person.isHost then
                                    text ""

                                  else
                                    button [ class "secondary", id ("make-host-" ++ String.fromInt person.id), onClick (Did (MakeHost person.id)) ] [ text "Make host" ]
                                , button [ class "secondary", id ("remove-" ++ String.fromInt person.id), onClick (Asked (RemovePlayer person.id)) ] [ text "Remove" ]
                                ]
                        ]

                  else
                    text ""
                ]
    in
    div [ class "host-body" ]
        [ if List.isEmpty room.people then
            p [] [ text "Nobody has joined yet." ]

          else
            div [ class "people" ] (List.map row room.people)
        , if teams && model.confirming == Just ShuffleTeams then
            confirmation "Shuffle the teams in the middle of a game? Undo can't put them back." "Shuffle" ShuffleTeams

          else if teams then
            button
                [ class "secondary"
                , id "host-shuffle"
                , onClick
                    (if inLobby then
                        Did ShuffleTeams

                     else
                        Asked ShuffleTeams
                    )
                ]
                [ text "Shuffle teams" ]

          else
            text ""
        , if inLobby then
            text ""

          else
            button [ class "secondary", id "host-add-person", onClick PressedAddPerson ] [ text "Add a player on this phone" ]
        ]


hostGame : RoomView -> GameView -> Html FrontendMsg
hostGame room game =
    div [ class "host-group" ]
        [ h2 [] [ text ("Round " ++ String.fromInt game.round ++ " of 3") ]
        , if game.moment == GameOver then
            p [] [ text "The game is over. Undo brings back the last word." ]

          else
            div [ class "host-group" ]
                [ button [ class "secondary", id "next-round", onClick (Did NextRound) ]
                    [ text
                        (if game.round >= 3 then
                            "Finish the game now"

                         else
                            "Skip to round " ++ String.fromInt (game.round + 1)
                        )
                    ]
                , button [ class "secondary", id "restart-round", onClick (Did RestartRound) ] [ text "Restart this round" ]
                ]
        , button [ class "secondary", id "undo-game", disabled (not room.canUndo), onClick (Did Undo) ] [ Icon.back, text "Undo the last thing" ]
        ]


startOver : FrontendModel -> RoomView -> List (Html FrontendMsg)
startOver model room =
    let
        ask key label action =
            button [ class "secondary", id key, onClick (Asked action) ] [ text label ]

        words =
            case room.mode of
                Fishbowl ->
                    { lobbyButton = "Back to the lobby, keep words"
                    , lobbyQuestion = "Go back to the lobby? Words stay, scores are cleared."
                    , againButton = "New game, new words"
                    , againQuestion = "Start a new game? Words and scores are cleared."
                    , switchCost = "its words and scores are cleared."
                    }

                _ ->
                    { lobbyButton = "Back to the lobby"
                    , lobbyQuestion = "Go back to the lobby? Points are cleared."
                    , againButton = "New game of " ++ Ui.gameName room.mode
                    , againQuestion = "Start a new game? Points are cleared."
                    , switchCost = "its points are cleared."
                    }

        others =
            Ui.otherGames room
    in
    [ div [ class "host-group" ]
        [ h2 [] [ text "Start over" ]
        , if model.confirming == Just BackToLobby then
            confirmation words.lobbyQuestion "Go back" BackToLobby

          else if model.confirming == Just PlayAgain then
            confirmation words.againQuestion "New game" PlayAgain

          else
            case List.filter (\mode -> model.confirming == Just (SwitchTo mode)) others of
                mode :: _ ->
                    confirmation ("Switch to " ++ Ui.gameName mode ++ "? This game ends, and " ++ words.switchCost) "Switch" (SwitchTo mode)

                [] ->
                    div [ class "host-group" ]
                        (ask "back-to-lobby" words.lobbyButton BackToLobby
                            :: ask "new-game" words.againButton PlayAgain
                            :: List.map (\mode -> ask ("host-switch-" ++ Ui.gameKey mode) ("Switch to " ++ Ui.gameName mode) (SwitchTo mode)) others
                        )
        ]
    , div [ class "host-group" ]
        [ h2 [] [ text ("Room " ++ room.code) ]
        , button [ class "secondary", id "host-share", onClick (PressedShare (model.origin ++ "/" ++ room.code)) ] [ Icon.share, text "Share the link" ]
        ]
    ]
