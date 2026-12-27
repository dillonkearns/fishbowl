module Moments exposing (App, Beat, Kind(..), Option, Scenario, beats, choiceSlug, fromQuery, keepStill, open, options, scenario, scenarios, setting, tick, toLink, update)

{-| Key moments to play through, at /moments. Each one is a real room with real
phones in it, but all of it is in this browser: `Game.apply` is the server, and
the phones run the same code as everybody's.

A scenario sets up a room just before something worth seeing, then has a script
of steps. A step is what somebody presses, or some time going by. People can tap
the phones as well.

To add one, write a `Scenario` and put it in `scenarios`. Everything is worked
out from the options, so the same link always shows the same thing.

-}

import Awards exposing (Title)
import Deep
import Depths
import Dict exposing (Dict)
import Effect.Time
import Finale
import Game exposing (Action(..), Clock(..), Mode(..), Phase(..), PlayerId, Room, Stage(..), TeamId)
import Recap
import Rides
import RoomView exposing (RoomView)
import Set exposing (Set)
import Sounds exposing (Sound)
import Things
import Titles
import Types exposing (..)


{-| What `Frontend.elm` does with a phone. It is passed in because that module
needs this one.
-}
type alias App =
    { newPhone : FrontendModel -> FrontendModel
    , update : FrontendMsg -> FrontendModel -> Told
    , receive : RoomView -> Int -> FrontendModel -> Told
    }


type alias Told =
    { model : FrontendModel, actions : List Action, sounds : List Sound }


type alias Scenario =
    { slug : String
    , game : String
    , title : String
    , about : String
    , options : Options -> List Option
    , room : Options -> Night
    , devices : Options -> Room -> List Device
    , beats : Options -> Room -> List Beat
    }


type alias Options =
    Dict String Int


type alias Option =
    { key : String, label : String, kind : Kind, usual : Int }


type Kind
    = Slider Int Int
    | Choice (List String)
    | -- 0 is whatever they earned.
      TitleChoice


type alias Device =
    { session : String, label : String, width : Int, height : Int }


{-| `pause` is how long to enjoy it before the script goes on by itself.
-}
type alias Beat =
    { says : String, does : Doing, pause : Int }


type Doing
    = Press (Room -> List ( String, FrontendMsg ))
    | -- Let time go by until the shared screen gets there.
      WaitUntil (FrontendModel -> Bool)


{-| A room, and what time it is there.
-}
type alias Night =
    { now : Int, room : Room }



-- OPTIONS


setting : String -> List Option -> Options -> Int
setting key all chosen =
    case ( Dict.get key chosen, List.filter (\option -> option.key == key) all ) of
        ( Just value, option :: _ ) ->
            inRange option value

        ( Nothing, option :: _ ) ->
            option.usual

        ( _, [] ) ->
            0


inRange : Option -> Int -> Int
inRange option value =
    case option.kind of
        Slider least most ->
            clamp least most value

        Choice choices ->
            clamp 0 (List.length choices - 1) value

        TitleChoice ->
            clamp 0 (List.length Awards.all) value


options : Moments -> List Option
options moments =
    (scenario moments.moment).options moments.options


beats : Moments -> List Beat
beats moments =
    let
        it =
            scenario moments.moment
    in
    it.beats moments.options (it.room moments.options).room


{-| How a choice is written in a link.
-}
choiceSlug : Kind -> Int -> String
choiceSlug kind value =
    let
        slug =
            String.toLower >> String.words >> String.join "-" >> String.filter (\c -> Char.isAlphaNum c || c == '-')
    in
    case kind of
        Slider _ _ ->
            String.fromInt value

        Choice choices ->
            List.drop value choices |> List.head |> Maybe.map slug |> Maybe.withDefault ""

        TitleChoice ->
            if value == 0 then
                "as-earned"

            else
                List.drop (value - 1) Awards.all |> List.head |> Maybe.map (Titles.name >> slug) |> Maybe.withDefault ""


fromSlug : Kind -> String -> Maybe Int
fromSlug kind text =
    let
        named count =
            List.range 0 (count - 1) |> List.filter (\value -> choiceSlug kind value == text) |> List.head
    in
    case kind of
        Slider _ _ ->
            String.toInt text

        Choice choices ->
            named (List.length choices)

        TitleChoice ->
            named (List.length Awards.all + 1)



-- LINKS


type alias Link =
    { moment : String, beat : Int, options : Options }


fromQuery : String -> String -> Link
fromQuery slug query =
    let
        it =
            scenario slug

        pairs =
            String.split "&" query
                |> List.filterMap
                    (\pair ->
                        case String.split "=" pair of
                            [ key, value ] ->
                                Just ( key, value )

                            _ ->
                                Nothing
                    )

        -- Some options are only there because of others, so read them twice.
        read known =
            it.options known
                |> List.filterMap
                    (\option ->
                        List.filter (\( key, _ ) -> key == option.key) pairs
                            |> List.head
                            |> Maybe.andThen (Tuple.second >> fromSlug option.kind)
                            |> Maybe.map (\value -> ( option.key, inRange option value ))
                    )
                |> Dict.fromList
    in
    { moment = it.slug
    , beat =
        List.filter (\( key, _ ) -> key == "beat") pairs
            |> List.head
            |> Maybe.andThen (Tuple.second >> String.toInt)
            |> Maybe.withDefault 0
            |> max 0
    , options = read (read Dict.empty)
    }


toLink : { a | moment : String, beat : Int, options : Options } -> String
toLink link =
    let
        it =
            scenario link.moment

        changed =
            it.options link.options
                |> List.filterMap
                    (\option ->
                        case Dict.get option.key link.options of
                            Just value ->
                                if inRange option value == option.usual then
                                    Nothing

                                else
                                    Just (option.key ++ "=" ++ choiceSlug option.kind (inRange option value))

                            Nothing ->
                                Nothing
                    )

        query =
            (if link.beat == 0 then
                []

             else
                [ "beat=" ++ String.fromInt link.beat ]
            )
                ++ changed
    in
    "/moments/"
        ++ it.slug
        ++ (if List.isEmpty query then
                ""

            else
                "?" ++ String.join "&" query
           )



-- PLAYING


open : App -> FrontendModel -> Link -> Moments
open app browser link =
    let
        window =
            case browser.room of
                PlayingMoments before ->
                    before.window

                _ ->
                    { width = 1440, height = 900 }
    in
    { moment = link.moment
    , beat = 0
    , options = link.options
    , room = (scenario link.moment |> .room) link.options |> .room
    , phones = []
    , now = 0
    , heardAt = Nothing
    , beatAt = 0
    , autoplay = False
    , frozen = False
    , offScript = False
    , only = Nothing
    , window = window
    }
        |> goTo app browser link.beat
        |> Tuple.first


{-| Start over, hurry through the steps before this one, and then do it for real.
-}
goTo : App -> FrontendModel -> Int -> Moments -> ( Moments, List Sound )
goTo app browser wanted moments =
    let
        it =
            scenario moments.moment

        night =
            it.room moments.options

        script =
            it.beats moments.options night.room

        beat =
            clamp 0 (List.length script) wanted

        blank =
            app.newPhone browser

        muted session =
            List.any (\before -> before.session == session && before.model.muted) moments.phones

        phone device =
            { session = device.session
            , label = device.label
            , width = device.width
            , height = device.height
            , model =
                { blank
                    | watching = device.session == screen
                    , muted = muted device.session
                    , keepStill = browser.keepStill
                    , now = night.now
                }
            }

        fresh =
            { moments
                | room = night.room
                , now = night.now
                , heardAt = Nothing
                , beatAt = night.now
                , beat = 0
                , offScript = False
                , frozen = False
                , phones = List.map phone (it.devices moments.options night.room)
            }
                |> tellPhones app
                |> Tuple.first

        hurry step before =
            perform app step before |> Tuple.first |> pass app step.pause |> Tuple.first
    in
    case List.drop (beat - 1) script |> List.head of
        Just step ->
            if beat == 0 then
                ( fresh, [] )

            else
                List.foldl hurry fresh (List.take (beat - 1) script) |> perform app step

        Nothing ->
            ( fresh, [] )


perform : App -> Beat -> Moments -> ( Moments, List Sound )
perform app beat moments =
    let
        ( next, sounds ) =
            case beat.does of
                Press who ->
                    List.foldl
                        (\( session, msg ) ( before, heard ) -> press app session msg before |> Tuple.mapSecond ((++) heard))
                        ( moments, [] )
                        (who moments.room)

                WaitUntil isThere ->
                    waitUntil app isThere 3000 ( moments, [] )
    in
    ( { next | beat = moments.beat + 1, beatAt = next.now }, sounds )


{-| Only what was heard last, or it would all come at once.
-}
waitUntil : App -> (FrontendModel -> Bool) -> Int -> ( Moments, List Sound ) -> ( Moments, List Sound )
waitUntil app isThere tries ( moments, sounds ) =
    if tries <= 0 || onTheScreen isThere moments then
        ( moments, sounds )

    else
        waitUntil app isThere (tries - 1) (pass app 50 moments)


onTheScreen : (FrontendModel -> Bool) -> Moments -> Bool
onTheScreen isThere moments =
    List.head moments.phones |> Maybe.map (.model >> isThere) |> Maybe.withDefault True


{-| Somebody presses something. If their phone isn't one of those on the page,
it still counts.
-}
press : App -> String -> FrontendMsg -> Moments -> ( Moments, List Sound )
press app session msg moments =
    let
        told =
            List.filter (\phone -> phone.session == session) moments.phones
                |> List.head
                |> Maybe.map (.model >> app.update msg)

        actions =
            case ( told, msg ) of
                ( Just it, _ ) ->
                    it.actions

                ( Nothing, Did action ) ->
                    [ action ]

                _ ->
                    []

        after =
            { moments
                | phones =
                    List.map
                        (\phone ->
                            case ( phone.session == session, told ) of
                                ( True, Just { model } ) ->
                                    { phone | model = model }

                                _ ->
                                    phone
                        )
                        moments.phones
                , room = List.foldl (act moments.now session) moments.room actions
            }

        heard =
            Maybe.map .sounds told |> Maybe.withDefault []
    in
    if List.isEmpty actions then
        ( after, heard )

    else
        tellPhones app after |> Tuple.mapSecond ((++) heard)


act : Int -> String -> Action -> Room -> Room
act now session action room =
    Game.apply { now = now, session = session, hostHere = True, here = Set.toList (everybodyHere room) } action room


{-| Nobody's phone ever goes quiet in a key moment.
-}
everybodyHere : Room -> Set String
everybodyHere room =
    Dict.values room.players |> List.map .session |> (::) screen |> Set.fromList


{-| Send every phone its own view of the room, like the server does.
-}
tellPhones : App -> Moments -> ( Moments, List Sound )
tellPhones app moments =
    let
        here =
            everybodyHere moments.room

        view session =
            RoomView.forPhone { now = moments.now, session = session, here = here, sharedScreen = True } moments.room
                |> withTitle moments
    in
    eachPhone (\phone -> app.receive (view phone.session) moments.now phone.model) moments


eachPhone : (MomentPhone -> Told) -> Moments -> ( Moments, List Sound )
eachPhone change moments =
    let
        told =
            List.map (\phone -> ( phone, change phone )) moments.phones
    in
    ( { moments | phones = List.map (\( phone, { model } ) -> { phone | model = model }) told }
    , List.concatMap (Tuple.second >> .sounds) told
    )


{-| Let time go by, in steps small enough for every phone to see it all.
-}
pass : App -> Int -> Moments -> ( Moments, List Sound )
pass app ms moments =
    let
        now =
            moments.now + min 50 ms

        ( ticked, sounds ) =
            eachPhone (\phone -> app.update (Ticked (Effect.Time.millisToPosix now)) phone.model) { moments | now = now }

        room =
            Game.tick now moments.room

        ( next, news ) =
            if room == moments.room then
                ( ticked, [] )

            else
                tellPhones app { ticked | room = room }
    in
    if ms <= 0 then
        ( moments, [] )

    else if ms <= 50 then
        ( next, sounds ++ news )

    else
        pass app (ms - 50) next |> Tuple.mapSecond ((++) (sounds ++ news))


tick : App -> Int -> Moments -> ( Moments, List Sound )
tick app time moments =
    let
        -- A page that was in the background carries on from where it was.
        ms =
            if waitsHere moments then
                0

            else
                Maybe.map (\before -> clamp 0 400 (time - before)) moments.heardAt |> Maybe.withDefault 0

        ( next, sounds ) =
            pass app ms { moments | heardAt = Just time }
    in
    if not moments.autoplay || moments.frozen then
        ( next, sounds )

    else
        let
            script =
                beats next

            soFar =
                next.now - next.beatAt

            -- Let a race or a countdown finish by itself, unless it's a long one.
            stillGoing =
                case List.drop next.beat script |> List.head |> Maybe.map .does of
                    Just (WaitUntil isThere) ->
                        soFar < pause + 6000 && not (onTheScreen isThere next)

                    _ ->
                        False

            pause =
                if next.beat == 0 then
                    1200

                else
                    List.drop (next.beat - 1) script |> List.head |> Maybe.map .pause |> Maybe.withDefault 0
        in
        if soFar < pause || stillGoing then
            ( next, sounds )

        else
            case List.drop next.beat script |> List.head of
                Just beat ->
                    perform app beat next |> Tuple.mapSecond ((++) sounds)

                Nothing ->
                    ( { next | autoplay = False }, sounds )


{-| The first title stays up until the next step, so there is time to look at it
and to try others. Only the room's clock stops, so everything still moves.
-}
waitsHere : Moments -> Bool
waitsHere moments =
    moments.moment == "titles" && moments.beat == 3 && not moments.autoplay && moments.now - moments.beatAt >= 1500


keepStill : Bool -> Moments -> Moments
keepStill still moments =
    { moments
        | phones =
            List.map
                (\phone ->
                    let
                        model =
                            phone.model
                    in
                    { phone | model = { model | keepStill = still } }
                )
                moments.phones
    }


update : App -> FrontendModel -> MomentsMsg -> Moments -> ( Moments, List Sound )
update app browser msg moments =
    case msg of
        MeasuredWindow width height ->
            ( { moments | window = { width = width, height = height } }, [] )

        PressedNextBeat ->
            case beats moments |> List.drop moments.beat |> List.head of
                Just beat ->
                    perform app beat { moments | frozen = False, heardAt = Nothing }

                Nothing ->
                    goTo app browser 0 moments

        PressedBeat beat ->
            goTo app browser beat { moments | autoplay = False }

        PressedAutoplay ->
            if moments.autoplay then
                ( { moments | autoplay = False }, [] )

            else if moments.beat >= List.length (beats moments) then
                goTo app browser 0 { moments | autoplay = True }

            else
                ( { moments | autoplay = True, frozen = False, heardAt = Nothing }, [] )

        PressedFreeze ->
            ( { moments | frozen = not moments.frozen, heardAt = Nothing }, [] )

        TurnedOption key value ->
            goTo app browser (showing key moments.beat) { moments | options = Dict.insert key value moments.options }

        ChoseOption key value ->
            goTo app browser (showing key moments.beat) { moments | options = Dict.insert key value moments.options }

        SettledOption ->
            ( moments, [] )

        PressedOnly session ->
            ( { moments
                | only =
                    if moments.only == Just session then
                        Nothing

                    else
                        Just session
              }
            , []
            )

        OnPhone session tapped ->
            let
                onScript =
                    case beats moments |> List.drop moments.beat |> List.head |> Maybe.map .does of
                        Just (Press who) ->
                            who moments.room == [ ( session, tapped ) ]

                        _ ->
                            False

                ( next, sounds ) =
                    press app session tapped { moments | frozen = False, heardAt = moments.heardAt }
            in
            ( if onScript then
                { next | beat = moments.beat + 1, beatAt = next.now }

              else
                { next | offScript = moments.offScript || next.room /= moments.room }
            , sounds
            )


{-| Choosing a title goes to where it's given out, or there would be nothing to see.
-}
showing : String -> Int -> Int
showing key beat =
    if List.member key [ "title", "count", "word" ] then
        max 3 beat

    else
        beat



-- PEOPLE


{-| The shared screen is the host's, and nobody plays on it.
-}
screen : String
screen =
    "screen"


phoneOf : PlayerId -> String
phoneOf id =
    "phone-" ++ String.fromInt id


nameOf : Room -> PlayerId -> String
nameOf room id =
    Dict.get id room.players |> Maybe.map .name |> Maybe.withDefault "Somebody"


teamNamed : Room -> TeamId -> String
teamNamed room team =
    List.drop team room.teamNames |> List.head |> Maybe.withDefault ""


people : Int -> Option
people least =
    { key = "people", label = "People", kind = Slider least 8, usual = max least 6 }


teams : Option
teams =
    { key = "teams", label = "Teams", kind = Slider 2 4, usual = 2 }


names : Option
names =
    { key = "names", label = "Names", kind = Choice [ "Everyday", "Long", "Longest" ], usual = 0 }


sizes : Option
sizes =
    { key = "screen", label = "Shared screen", kind = Choice [ "Duo open", "Laptop", "Phone" ], usual = 0 }


crowd : List Option
crowd =
    [ people 4, teams, names, sizes ]


castNames : Int -> List String
castNames which =
    case which of
        0 ->
            [ "Dillon", "Maya", "Sam", "Rosa", "Theo", "June", "Omar", "Nell" ]

        1 ->
            [ "Bartholomew", "Maximiliana", "Uncle Christopher", "Grandma Josephine", "Montgomery", "Alexandria", "Cousin Frederick", "Mary Elizabeth" ]

        _ ->
            [ "Wolfeschlegelsteinha", "Wwwwwwwwwwwwwwwwwwww", "Hubertblainewolfesch", "Mmmmmmmmmmmmmmmmmmmm", "Ooooooooooooooooooop", "Wilhelmina Wigglesto", "Bartholomew The Thir", "Maximilianachristina" ]


{-| Everybody has joined, one team after another.
-}
gathered : List Option -> Options -> Mode -> Int -> Night
gathered all chosen mode wordsEach =
    let
        get key =
            setting key all chosen

        howMany =
            get "people"

        joins index name =
            act began (phoneOf (index + 1)) (Join name (List.drop index [ 12, 2, 8, 5, 14, 0, 19, 9 ] |> List.head |> Maybe.withDefault index))

        room =
            Game.newRoom { code = "REEF", now = began, session = screen }
                |> act began screen (ChooseMode mode)
                |> act began screen (SetTeamCount (max 2 (min (howMany // 2) (get "teams"))))
                |> act began screen (SetWordsPerPlayer wordsEach)
    in
    { now = began
    , room = List.foldl identity room (List.take howMany (castNames (get "names")) |> List.indexedMap joins)
    }


began : Int
began =
    1700000000000


wordBank : List String
wordBank =
    [ "Lighthouse", "Karaoke", "Tax return", "Snorkel", "Dolly Parton", "Bagpipes", "Jury duty", "Crouton", "Moonwalk", "Garden gnome", "Leaf blower", "Mermaid", "Casserole", "The Titanic", "Mustache", "Bingo", "Submarine", "Trampoline", "Grandma's couch", "Lost sock", "Hot tub", "Accordion", "Parallel parking", "Beef jerky" ]


writes : List String -> PlayerId -> Night -> Night
writes bank id night =
    let
        each =
            night.room.wordsPerPlayer

        word index =
            bank |> List.drop (modBy (List.length bank) ((id - 1) * each + index)) |> List.head |> Maybe.withDefault "Crouton"
    in
    { night
        | room =
            List.range 0 (each - 1)
                |> List.foldl (\index -> act night.now (phoneOf id) (SetWord id index (word index))) night.room
    }


does : String -> Action -> Night -> Night
does session action night =
    { night | room = act night.now session action night.room }


later : Int -> Night -> Night
later ms night =
    { night | now = night.now + ms }


{-| Everybody's words are in and the first round is open.
-}
fishbowlStarted : List Option -> Options -> Int -> List String -> Night
fishbowlStarted all chosen wordsEach bank =
    let
        lobby =
            gathered all chosen Fishbowl wordsEach
    in
    List.foldl (\id -> writes bank id >> later 1000 >> does (phoneOf id) (Finalize id)) lobby (Dict.keys lobby.room.players)
        |> does screen StartGame


{-| Things that aren't up to any one phone, like how deep somebody is hiding.
-}
fix : (Room -> Room) -> Night -> Night
fix change night =
    { night | room = change night.room }



-- READING A GAME OF FISHBOWL


playing : Room -> Maybe Game.Game
playing room =
    case room.phase of
        Playing game ->
            Just game

        _ ->
            Nothing


{-| Whoever is giving clues, or is about to.
-}
giver : Room -> PlayerId
giver room =
    playing room
        |> Maybe.andThen
            (\game ->
                case Game.turnOf game.stage |> Maybe.andThen .player of
                    Just id ->
                        Just id

                    Nothing ->
                        Game.whoIsUp room game
            )
        |> Maybe.withDefault 1


{-| Somebody on the team that's waiting.
-}
waiting : Room -> PlayerId
waiting room =
    let
        team =
            Maybe.andThen (Game.daringTeam room) (playing room)
    in
    Dict.toList room.players |> List.filter (\( _, p ) -> Just p.team == team) |> List.map Tuple.first |> List.head |> Maybe.withDefault 2


wordInPlay : Room -> Maybe Game.WordId
wordInPlay room =
    playing room |> Maybe.andThen (.bowl >> List.head)


wordsLeft : Room -> Int
wordsLeft room =
    playing room |> Maybe.map (.bowl >> List.length) |> Maybe.withDefault 0


fromGiver : (Room -> List Action) -> Room -> List ( String, FrontendMsg )
fromGiver what room =
    what room |> List.map (\action -> ( phoneOf (giver room), Did action ))


getsIt : Doing
getsIt =
    Press (fromGiver (wordInPlay >> Maybe.map (Guessed >> List.singleton) >> Maybe.withDefault []))


taps : String -> Action -> Doing
taps session action =
    Press (\_ -> [ ( session, Did action ) ])


{-| A turn that is under way.
-}
startsTurn : Night -> Night
startsTurn night =
    let
        session =
            phoneOf (giver night.room)
    in
    night |> does session ClaimClues |> does session StartClock


{-| Get this many words, taking this long over all of them.
-}
gets : Int -> Int -> Night -> Night
gets count ms night =
    let
        paces =
            List.range 0 (count - 1) |> List.map (\i -> List.drop (modBy 6 i) [ 5, 14, 7, 19, 4, 11 ] |> List.head |> Maybe.withDefault 10)

        one share before =
            let
                session =
                    phoneOf (giver before.room)

                -- A new round goes on with the same clock.
                ready =
                    case playing before.room |> Maybe.map .stage of
                        Just (RoundBreak _) ->
                            does session StartClock before

                        _ ->
                            before
            in
            case wordInPlay ready.room of
                Just word ->
                    ready |> later (ms * share // max 1 (List.sum paces)) |> does session (Guessed word)

                Nothing ->
                    ready
    in
    List.foldl one night paces



-- WHERE A PHONE HAS GOT TO


inRoom : (RoomView -> Bool) -> FrontendModel -> Bool
inRoom check model =
    case model.room of
        InRoom room ->
            check room

        _ ->
            False


recapIs : (Recap.Moment -> Bool) -> FrontendModel -> Bool
recapIs check model =
    case ( model.room, model.recap ) of
        ( InRoom room, Just { from, about } ) ->
            check (Recap.momentAfter (model.now - from) room about)

        ( InRoom room, Nothing ) ->
            Recap.goesOn room

        _ ->
            False


isRacing : Recap.Moment -> Bool
isRacing moment =
    case moment of
        Recap.Racing _ ->
            True

        _ ->
            False


landed : Beat
landed =
    { says = "The boats land", does = WaitUntil (recapIs (not << isRacing)), pause = 3400 }


walksUp : Beat
walksUp =
    { says = "The next person walks up", does = WaitUntil (recapIs (\moment -> not (isRacing moment) && moment /= Recap.Landed)), pause = 5000 }


timeRunsOut : Beat
timeRunsOut =
    { says = "Time runs out"
    , does =
        WaitUntil
            (inRoom
                (\room ->
                    case Maybe.map .moment room.game of
                        Just (RoomView.Guessing _) ->
                            False

                        _ ->
                            True
                )
            )
    , pause = 2600
    }


secondsAtMost : Int -> FrontendModel -> Bool
secondsAtMost seconds model =
    inRoom
        (\room ->
            case Maybe.map .moment room.game of
                Just (RoomView.Guessing turn) ->
                    Game.remainingMs (model.now + model.serverAhead) turn.clock <= seconds * 1000

                _ ->
                    True
        )
        model


finaleIs : (Finale.Moment -> Bool) -> FrontendModel -> Bool
finaleIs check model =
    case model.room of
        InRoom room ->
            check (Finale.momentNow model room)

        _ ->
            False



-- DEVICES


{-| The iPhone Duo open and on its side, a laptop, or somebody's phone.
-}
sharedScreen : Options -> Device
sharedScreen chosen =
    let
        ( width, height ) =
            case setting sizes.key [ sizes ] chosen of
                0 ->
                    ( 951, 669 )

                1 ->
                    ( 1440, 900 )

                _ ->
                    ( 402, 874 )
    in
    { session = screen, label = "The shared screen", width = width, height = height }


handset : Room -> PlayerId -> String -> Device
handset room id role =
    { session = phoneOf id
    , label =
        nameOf room id
            ++ (if role == "" then
                    ""

                else
                    ", " ++ role
               )
    , width = 402
    , height = 874
    }



-- SCENARIOS


scenarios : List Scenario
scenarios =
    [ pullsAhead, firstWord, dare, emptiesBowl, stealAHat, whoWroteIt, foundThem, crown, titles ]


scenario : String -> Scenario
scenario slug =
    List.filter (\it -> it.slug == slug) scenarios |> List.head |> Maybe.withDefault pullsAhead


pullsAhead : Scenario
pullsAhead =
    let
        all =
            [ { key = "words", label = "Words this turn", kind = Slider 0 9, usual = 5 }
            , { key = "was-first", label = "First team had", kind = Slider 0 20, usual = 5 }
            , { key = "was-second", label = "Second team had", kind = Slider 0 20, usual = 8 }
            , { key = "round", label = "Round", kind = Slider 1 3, usual = 2 }
            ]
                ++ crowd

        words chosen =
            setting "words" all chosen
    in
    { slug = "pulls-ahead"
    , game = "Fishbowl"
    , title = "A team pulls ahead"
    , about = "The buzzer goes, and the boats move one point at a time. Set the scores to see it taken, tied or missed."
    , options = always all
    , room =
        \chosen ->
            let
                had team =
                    case team of
                        0 ->
                            setting "was-first" all chosen

                        1 ->
                            setting "was-second" all chosen

                        _ ->
                            max 0 (setting "was-second" all chosen - 3 * (team - 1))

                night =
                    fishbowlStarted all chosen 3 wordBank

                rounds =
                    List.repeat (setting "round" all chosen - 1) NextRound

                scores =
                    List.indexedMap (\team _ -> AdjustScore team (had team)) night.room.teamNames
            in
            List.foldl (does screen) night (rounds ++ scores)
                |> startsTurn
                |> gets (max 0 (words chosen - 1)) 52000
                |> later
                    (if words chosen > 1 then
                        1500

                     else
                        53500
                    )
    , devices = \chosen room -> [ sharedScreen chosen, handset room (giver room) "giving clues", handset room (waiting room) "on the other team" ]
    , beats =
        \chosen room ->
            (if words chosen == 0 then
                []

             else
                [ { says = nameOf room (giver room) ++ " gets one more", does = getsIt, pause = 2000 } ]
            )
                ++ [ timeRunsOut
                   , landed
                   , walksUp
                   , { says = "The room is ready for the next turn", does = WaitUntil (\model -> model.recap == Nothing), pause = 3000 }
                   ]
    }


firstWord : Scenario
firstWord =
    let
        all =
            { key = "words", label = "Words", kind = Choice [ "Everyday", "Long", "Endless" ], usual = 0 } :: crowd

        bank chosen =
            case setting "words" all chosen of
                0 ->
                    wordBank

                1 ->
                    [ "Getting stuck in an elevator", "Congratulations", "The person who invented socks", "Refrigerator repairman", "Trying to leave a party" ]

                _ ->
                    [ "Supercalifragilisticexpialidocious", "Pneumonoultramicroscopicsilicovolcanoconiosis", "Taking a really long time to say goodbye at the front door", "Llanfairpwllgwyngyllgogerychwyrndrobwllllantysiliogogogoch" ]
    in
    { slug = "first-word"
    , game = "Fishbowl"
    , title = "A whole turn"
    , about = "From “Start my turn” to the buzzer. The word is only ever on one phone."
    , options = always all
    , room = \chosen -> fishbowlStarted all chosen 3 (bank chosen)
    , devices = \chosen room -> [ sharedScreen chosen, handset room (giver room) "giving clues", handset room (waiting room) "on the other team" ]
    , beats =
        \_ room ->
            let
                who =
                    nameOf room (giver room)
            in
            [ { says = who ++ " starts the turn", does = Press (fromGiver (\_ -> [ ClaimClues ])), pause = 2500 }
            , { says = who ++ " sees the first word", does = Press (fromGiver (\_ -> [ StartClock ])), pause = 3500 }
            , { says = "Somebody guesses it", does = getsIt, pause = 2500 }
            , { says = who ++ " skips one", does = Press (fromGiver (wordInPlay >> Maybe.map (Skip >> List.singleton) >> Maybe.withDefault [])), pause = 2500 }
            , { says = "And another", does = getsIt, pause = 2500 }
            , { says = "Ten seconds left", does = WaitUntil (secondsAtMost 10), pause = 5000 }
            , timeRunsOut
            , landed
            , walksUp
            ]
    }


dare : Scenario
dare =
    let
        all =
            [ { key = "went", label = "How it goes", kind = Choice [ "Kept it up", "Slipped" ], usual = 0 }
            , { key = "points", label = "Points", kind = Slider 1 3, usual = 2 }
            , { key = "card", label = "Which dare", kind = Slider 1 3, usual = 1 }
            , { key = "round", label = "Round", kind = Slider 1 3, usual = 1 }
            ]
                ++ crowd

        get key =
            setting key all
    in
    { slug = "dare"
    , game = "Fishbowl"
    , title = "A dare"
    , about = "The waiting team bets that you can't do it in a British accent."
    , options = always all
    , room =
        \chosen ->
            List.foldl (does screen) (fishbowlStarted all chosen 3 wordBank) (List.repeat (get "round" chosen - 1) NextRound)
    , devices = \chosen room -> [ sharedScreen chosen, handset room (giver room) "giving clues", handset room (waiting room) "doing the daring" ]
    , beats =
        \chosen room ->
            let
                who =
                    nameOf room (giver room)

                offer now =
                    playing now
                        |> Maybe.andThen (.dares >> List.drop (get "card" chosen - 1) >> List.head)
                        |> Maybe.map (\text -> [ ( phoneOf (waiting room), Did (OfferDare text (get "points" chosen)) ) ])
                        |> Maybe.withDefault []

                kept =
                    get "went" chosen == 0
            in
            [ { says = nameOf room (waiting room) ++ " picks a dare", does = Press offer, pause = 3500 }
            , { says = who ++ " starts the turn", does = Press (fromGiver (\_ -> [ ClaimClues ])), pause = 3500 }
            , { says = who ++ " takes the dare", does = Press (fromGiver (\_ -> [ TakeDare ])), pause = 3500 }
            , { says = "Somebody guesses it", does = getsIt, pause = 2500 }
            , { says = "The turn ends, and the room decides", does = taps screen EndTurn, pause = 6500 }
            , { says =
                    if kept then
                        who ++ " kept it up"

                    else
                        who ++ " slipped"
              , does = taps screen (JudgeDare kept)
              , pause = 2600
              }
            , landed
            , walksUp
            ]
    }


emptiesBowl : Scenario
emptiesBowl =
    let
        all =
            [ { key = "seconds", label = "Seconds left", kind = Slider 5 50, usual = 24 }
            , { key = "round", label = "Round", kind = Slider 1 2, usual = 1 }
            ]
                ++ crowd
    in
    { slug = "empties-bowl"
    , game = "Fishbowl"
    , title = "The bowl runs dry"
    , about = "The last word goes with time still on the clock, so the same person carries on into the next round."
    , options = always all
    , room =
        \chosen ->
            let
                night =
                    List.foldl (does screen) (fishbowlStarted all chosen 1 wordBank) (List.repeat (setting "round" all chosen - 1) NextRound)
            in
            night |> startsTurn |> gets (wordsLeft night.room - 1) (60000 - 1000 * setting "seconds" all chosen)
    , devices = \chosen room -> [ sharedScreen chosen, handset room (giver room) "giving clues" ]
    , beats =
        \chosen room ->
            [ { says = nameOf room (giver room) ++ " gets the last word", does = getsIt, pause = 3000 }
            , { says = nameOf room (giver room) ++ " keeps going", does = WaitUntil (recapIs (\moment -> not (isRacing moment) && moment /= Recap.Landed)), pause = 5000 }
            , { says = "Round " ++ String.fromInt (setting "round" all chosen + 1) ++ " starts on the same clock", does = Press (fromGiver (\_ -> [ StartClock ])), pause = 3000 }
            , { says = "A word from last round comes back", does = getsIt, pause = 3000 }
            , timeRunsOut
            , landed
            ]
    }


stealAHat : Scenario
stealAHat =
    { slug = "steal-a-hat"
    , game = "Fishbowl"
    , title = "Somebody steals a hat"
    , about = "The lobby while words are coming in: boats launch, captains choose, and nobody's hat is safe."
    , options = always crowd
    , room =
        \chosen ->
            let
                lobby =
                    gathered crowd chosen Fishbowl 3
            in
            List.foldl (writes wordBank) lobby (Dict.keys lobby.room.players) |> later 60000
    , devices = \chosen room -> [ sharedScreen chosen, handset room 2 "", handset room 3 "" ]
    , beats =
        \_ room ->
            let
                maya =
                    nameOf room 2

                sam =
                    nameOf room 3

                team =
                    Dict.get 2 room.players |> Maybe.map .team |> Maybe.withDefault 1

                -- Anything but the one they were given.
                otherRide now =
                    List.filter (\ride -> not (List.member ride (Dict.values now.rides))) Rides.all
                        |> List.head
                        |> Maybe.map (\ride -> [ ( phoneOf 2, Did (PickRide team ride) ) ])
                        |> Maybe.withDefault []

                finish id =
                    ( phoneOf id, Did (Finalize id) )
            in
            [ { says = maya ++ " drops the first words in, and gets a boat", does = taps (phoneOf 2) (Finalize 2), pause = 3500 }
            , { says = maya ++ " picks a different ride", does = Press otherRide, pause = 3000 }
            , { says = sam ++ " finishes too", does = taps (phoneOf 3) (Finalize 3), pause = 4500 }
            , { says = sam ++ " steals " ++ maya ++ "'s hat", does = taps (phoneOf 3) (StealHat 3 2), pause = 4500 }
            , { says = maya ++ " steals it back", does = taps (phoneOf 2) (StealHat 2 3), pause = 4500 }
            , { says = "Everybody else finishes"
              , does = Press (.players >> Dict.filter (\_ p -> not p.finalized) >> Dict.keys >> List.map finish)
              , pause = 4000
              }
            , { says = "The game starts", does = taps screen StartGame, pause = 5000 }
            ]
    }


{-| The answers being read, if that is what the room is doing.
-}
thingsRound : Room -> Maybe ( Things.State, Things.Round )
thingsRound room =
    case room.phase of
        PlayingThings { state } ->
            case state.stage of
                Things.Reading reading ->
                    Just ( state, reading )

                _ ->
                    Nothing

        _ ->
            Nothing


{-| The answers that whoever is up could guess. The ones by whoever joined first
come last, so they stay in the round for longest.
-}
catchable : Things.State -> Things.Round -> List Int
catchable state reading =
    List.filter (\answer -> answer.guessedBy == Nothing && Just answer.by /= reading.turn && Just answer.by /= state.judge) reading.answers
        |> List.sortBy (\answer -> -answer.by)
        |> List.map .id


{-| Who is up, and an answer that they could get right.
-}
nextCatch : Room -> Maybe ( Int, Int )
nextCatch room =
    thingsRound room
        |> Maybe.andThen (\( state, reading ) -> Maybe.map2 Tuple.pair reading.turn (catchable state reading |> List.head))


whoWroteIt : Scenario
whoWroteIt =
    let
        all =
            [ { key = "prompt", label = "Prompt", kind = Choice [ "Short", "Medium", "Long" ], usual = 0 }
            , { key = "answers", label = "Answers", kind = Choice [ "Short", "Long" ], usual = 0 }
            , { key = "people", label = "People", kind = Slider 3 8, usual = 5 }
            , names
            , sizes
            ]

        prompt chosen =
            case setting "prompt" all chosen of
                0 ->
                    "Things you shouldn't lick"

                1 ->
                    "Things people pretend to understand at parties"

                _ ->
                    "Things you'd say to a houseguest who has now been here for three weeks and has started moving the furniture around"

        answers chosen =
            if setting "answers" all chosen == 0 then
                [ "A frozen flagpole", "Batteries", "The good silverware", "Uncle Rob", "A cactus", "Somebody else's spoon", "Wallpaper", "The dog" ]

            else
                List.repeat 4 [ "The handrail at the airport, and before you ask, yes, I am speaking from experience here", "Anything my brother has described as “probably fine”, which is most of our refrigerator" ] |> List.concat

        writesAnswer chosen id =
            ( phoneOf id, InThings (Things.WriteAnswer id (List.drop (id - 1) (answers chosen) |> List.head |> Maybe.withDefault "The dog")) )

        rightOne room =
            nextCatch room |> Maybe.map (\( who, card ) -> [ ( phoneOf 1, Did (InThings (Things.GuessedRight card who)) ) ]) |> Maybe.withDefault []

        wrongOne room =
            nextCatch room |> Maybe.map (\( who, _ ) -> [ ( phoneOf 1, Did (InThings (Things.GuessedWrong who)) ) ]) |> Maybe.withDefault []
    in
    { slug = "who-wrote-it"
    , game = "Things"
    , title = "Somebody gets caught"
    , about = "The judge reads the answers out, and the room works out who wrote what."
    , options = always all
    , room =
        \chosen ->
            let
                night =
                    gathered all chosen Things 3
                        |> does screen StartGame
                        |> does (phoneOf 1) (InThings Things.ClaimJudge)
                        |> does (phoneOf 1) (InThings (Things.PickPrompt (prompt chosen)))
            in
            Dict.keys night.room.players
                |> List.filter ((/=) 2)
                |> List.foldl (\id -> does (Tuple.first (writesAnswer chosen id)) (Tuple.second (writesAnswer chosen id))) night
    , devices = \chosen room -> [ sharedScreen chosen, handset room 1 "the judge", handset room 2 "" ]
    , beats =
        \chosen room ->
            let
                judge =
                    nameOf room 1
            in
            [ { says = nameOf room 2 ++ " is the last to answer", does = Press (\_ -> [ writesAnswer chosen 2 |> Tuple.mapSecond Did ]), pause = 3000 }
            , { says = judge ++ " reads them all out", does = taps (phoneOf 1) (InThings Things.StartReading), pause = 4000 }
            , { says = "Somebody guesses right, so " ++ judge ++ " taps that answer", does = Press rightOne, pause = 5000 }
            , { says = "They go again and get it wrong, so the turn moves on", does = Press wrongOne, pause = 4000 }
            , { says = "The next person catches somebody too", does = Press rightOne, pause = 5000 }
            , { says = "The rest are caught"
              , does =
                    Press
                        (\now ->
                            case thingsRound now of
                                Just ( state, reading ) ->
                                    catchable state reading
                                        |> List.map (\card -> ( phoneOf 1, Did (InThings (Things.GuessedRight card (Maybe.withDefault 0 reading.turn))) ))

                                Nothing ->
                                    []
                        )
              , pause = 5000
              }
            , { says = "On to the next judge", does = taps (phoneOf 1) (InThings Things.NextPrompt), pause = 4000 }
            ]
    }


foundThem : Scenario
foundThem =
    let
        all =
            [ { key = "at", label = "Hiding at, in metres", kind = Slider Deep.shallowest Deep.deepest, usual = 62 }
            , { key = "off-by", label = "The dive is off by", kind = Slider -40 40, usual = -12 }
            , { key = "light", label = "The flashlight goes", kind = Choice [ "The right way", "The wrong way" ], usual = 1 }
            , { key = "opposites", label = "Opposites", kind = Choice [ "Short", "Long" ], usual = 0 }
            ]
                ++ crowd

        hidingAt =
            setting "at" all

        divesTo chosen =
            clamp Deep.shallowest Deep.deepest (hidingAt chosen + setting "off-by" all chosen)

        up chosen =
            (hidingAt chosen < divesTo chosen) == (setting "light" all chosen == 0)

        pair chosen =
            if setting "opposites" all chosen == 0 then
                { top = "Bad gift", bottom = "Good gift" }

            else
                List.filter (\one -> one.top == "Finger food") Depths.all |> List.head |> Maybe.withDefault { top = "Finger food", bottom = "Needs a knife and fork" }

        clue chosen =
            if setting "opposites" all chosen == 0 then
                "“A puppy.”"

            else
                "“Lasagna.”"
    in
    { slug = "found-them"
    , game = "Deep Down"
    , title = "The flashlight finds them"
    , about = "One dives, the other team shines a light, and everybody holds their breath. Off by 0 is a perfect dive."
    , options = always all
    , room =
        \chosen ->
            gathered all chosen DeepDown 3
                |> does screen StartGame
                |> fix (inDeep (\state -> { state | at = hidingAt chosen, pair = pair chosen }))
    , devices =
        \chosen room ->
            [ sharedScreen chosen
            , handset room (divingTeam room).hider "hiding"
            , handset room (divingTeam room).diver "diving"
            , handset room (divingTeam room).bearer "with the flashlight"
            ]
    , beats =
        \chosen room ->
            let
                { hider, diver, bearer } =
                    divingTeam room

                direction =
                    if up chosen then
                        "up"

                    else
                        "down"
            in
            [ { says = nameOf room hider ++ " hides", does = taps (phoneOf hider) (InDeep Deep.ClaimHiding), pause = 4000 }
            , { says = "Out loud: " ++ clue chosen, does = taps (phoneOf hider) (InDeep Deep.SaidIt), pause = 3000 }
            , { says = nameOf room diver ++ " drags to a depth", does = Press (\_ -> [ ( phoneOf diver, NudgedDepth (divesTo chosen) ) ]), pause = 3000 }
            , { says = nameOf room diver ++ " dives", does = taps (phoneOf diver) (InDeep (Deep.Dive (divesTo chosen))), pause = 3500 }
            , { says = nameOf room bearer ++ " points the flashlight " ++ direction, does = Press (\_ -> [ ( phoneOf bearer, PointedFlashlight (up chosen) ) ]), pause = 2000 }
            , { says = nameOf room bearer ++ " shines it", does = taps (phoneOf bearer) (InDeep (Deep.Shine (up chosen))), pause = 8000 }
            , { says = "Now everybody knows", does = WaitUntil (\model -> model.diveFrom == Nothing), pause = 4000 }
            , { says = "The other team hides", does = taps (phoneOf bearer) (InDeep Deep.NextClue), pause = 4000 }
            ]
    }


{-| Who does what for this clue in Deep Down.
-}
divingTeam : Room -> { hider : PlayerId, diver : PlayerId, bearer : PlayerId }
divingTeam room =
    case room.phase of
        PlayingDeep { state } ->
            let
                first team except =
                    Deep.divers { team = team, clue = state.clue, except = except } room.players |> List.head |> Maybe.withDefault 1
            in
            { hider = Maybe.withDefault 1 state.hider
            , diver = first state.team state.hider
            , bearer = first state.light Nothing
            }

        _ ->
            { hider = 1, diver = 3, bearer = 2 }


inDeep : (Deep.State -> Deep.State) -> Room -> Room
inDeep change room =
    case room.phase of
        PlayingDeep game ->
            { room | phase = PlayingDeep { game | state = change game.state } }

        _ ->
            room


titles : Scenario
titles =
    { slug = "titles"
    , game = "Any game"
    , title = "Everybody gets a title"
    , about = "The whole ending, from the count to the lobby after it. Pick any title to see it given out first."
    , options = titleOptions
    , room =
        \chosen ->
            let
                night =
                    case setting "game" (titleOptions chosen) chosen of
                        0 ->
                            nearlyOver chosen

                        1 ->
                            thingsNearlyOver chosen

                        _ ->
                            deepNearlyOver chosen

                wins =
                    setting "wins" (titleOptions chosen) chosen
            in
            fix (\room -> { room | players = Dict.map (\id p -> { p | wins = modBy (wins + 1) (id * 2) }) room.players }) night
    , devices =
        \chosen room ->
            [ sharedScreen chosen, handset room 1 "", handset room 2 "" ]
    , beats =
        \_ room ->
            [ { says = "The game ends, and the count starts"
              , does =
                    Press
                        (\now ->
                            case now.phase of
                                Playing _ ->
                                    fromGiver (wordInPlay >> Maybe.map (Guessed >> List.singleton) >> Maybe.withDefault []) now

                                PlayingThings _ ->
                                    [ ( screen, Did (InThings Things.Finish) ) ]

                                PlayingDeep _ ->
                                    [ ( screen, Did (InDeep Deep.Finish) ) ]

                                Lobby ->
                                    []
                        )
              , pause = 2600
              }
            , { says = "The winner", does = WaitUntil (finaleIs (not << isCounting)), pause = 3400 }
            , { says = "The first title"
              , does =
                    WaitUntil
                        (finaleIs
                            (\moment ->
                                case moment of
                                    Finale.Revealing { place, named } ->
                                        place > 0 || named

                                    Finale.Done ->
                                        True

                                    _ ->
                                        False
                            )
                        )
              , pause = 9000
              }
            , { says = "All of them at once", does = Press (\_ -> List.map (\one -> ( one, PressedSkipTitles )) [ screen, phoneOf 1, phoneOf 2 ]), pause = 5000 }
            , { says = "Back in the lobby, titles and all"
              , does =
                    Press
                        (\_ ->
                            [ ( screen
                              , Did
                                    (case room.phase of
                                        Playing _ ->
                                            PlayAgain

                                        _ ->
                                            BackToLobby
                                    )
                              )
                            ]
                        )
              , pause = 4000
              }
            ]
    }


{-| The end of a game of Things, for what happens to the crown.
-}
crown : Scenario
crown =
    let
        all =
            [ { key = "had", label = "Who had it", kind = Choice [ "Somebody else", "The winner", "Nobody" ], usual = 0 }
            , { key = "went", label = "How it went", kind = Choice [ "Close", "Runaway", "Comeback", "Tie" ], usual = 1 }
            , { key = "streak", label = "Won in a row", kind = Slider 1 9, usual = 1 }
            ]
                ++ crowd

        leaders room =
            case room.phase of
                PlayingThings { state } ->
                    Dict.toList state.points |> List.map (\( id, points ) -> { id = id, points = points }) |> Things.leader |> List.map .id

                _ ->
                    []

        wearer chosen room =
            case setting "had" all chosen of
                0 ->
                    Dict.keys room.players |> List.filter (\id -> not (List.member id (leaders room))) |> List.head

                1 ->
                    List.head (leaders room)

                _ ->
                    Nothing
    in
    { slug = "crown"
    , game = "Things"
    , title = "The crown changes heads"
    , about = "Whoever won the last game of Things wears it. Somebody has to win outright to take it."
    , options = always all
    , room =
        \chosen ->
            thingsNearlyOver (Dict.insert "went" (setting "went" all chosen) chosen)
                |> fix (\room -> { room | crown = wearer chosen room |> Maybe.map (\id -> { on = id, streak = setting "streak" all chosen }) })
    , devices = \chosen room -> [ sharedScreen chosen, handset room 1 "", handset room 2 "" ]
    , beats =
        \_ _ ->
            [ { says = "The game ends, and the count starts", does = taps screen (InThings Things.Finish), pause = 2600 }
            , { says = "The crown goes to the winner", does = WaitUntil (finaleIs (not << isCounting)), pause = 3400 }
            , { says = "Every title at once", does = Press (\_ -> List.map (\one -> ( one, PressedSkipTitles )) [ screen, phoneOf 1, phoneOf 2 ]), pause = 4000 }
            , { says = "The champ wears it in the next game", does = taps screen PlayAgain, pause = 4000 }
            ]
    }


isCounting : Finale.Moment -> Bool
isCounting moment =
    case moment of
        Finale.Counting _ ->
            True

        _ ->
            False


titleOptions : Options -> List Option
titleOptions chosen =
    { key = "title", label = "The first title", kind = TitleChoice, usual = 0 }
        :: (if Maybe.withDefault 0 (Dict.get "title" chosen) == 0 then
                []

            else
                [ { key = "count", label = "The number in it", kind = Slider 0 60, usual = 3 }
                , { key = "word", label = "The word in it", kind = Choice [ "Short", "Long", "None" ], usual = 0 }
                ]
           )
        ++ [ { key = "game", label = "Game", kind = Choice [ "Fishbowl", "Things", "Deep Down" ], usual = 0 }
           , { key = "went", label = "How it went", kind = Choice [ "Close", "Runaway", "Comeback", "Tie" ], usual = 0 }
           , { key = "wins", label = "Wins before this", kind = Slider 0 4, usual = 0 }
           ]
        ++ crowd


{-| The title that was asked for goes first, so there's no waiting for it.
Whoever had really earned it gets the one it replaces.
-}
withTitle : Moments -> RoomView -> RoomView
withTitle moments view =
    let
        all =
            titleOptions moments.options

        get key =
            setting key all moments.options

        title : Maybe Title
        title =
            if moments.moment == "titles" && get "title" > 0 then
                List.drop (get "title" - 1) Awards.all |> List.head

            else
                Nothing
    in
    case ( title, view.awards ) of
        ( Just wanted, first :: others ) ->
            { view
                | awards =
                    { player = first.player
                    , title = wanted
                    , count = get "count"
                    , other = List.head others |> Maybe.map .player
                    , word =
                        case get "word" of
                            0 ->
                                if wanted == Awards.Daredevil then
                                    Just "Talk like a used car salesman"

                                else
                                    Just "Crouton"

                            1 ->
                                Just "Taking a really long time to say goodbye at the door"

                            _ ->
                                Nothing
                    }
                        :: List.map
                            (\award ->
                                if award.title == wanted then
                                    { first | player = award.player }

                                else
                                    award
                            )
                            others
            }

        _ ->
            view



-- WHOLE GAMES, FOR THE ENDING


{-| What every team ends up with, out of this many points.
-}
finalScores : Int -> Int -> Int -> List Int
finalScores went points howMany =
    let
        split rest among =
            List.range 0 (among - 1)
                |> List.map
                    (\i ->
                        rest
                            // max 1 among
                            + (if i < modBy (max 1 among) rest then
                                1

                               else
                                0
                              )
                    )

        even =
            points // howMany
    in
    case went of
        0 ->
            (even + 1) :: split (points - even - 1) (howMany - 1)

        1 ->
            (points * 13 // 20) :: split (points - points * 13 // 20) (howMany - 1)

        2 ->
            -- The last team, which spends most of the game behind.
            split (points - even - 2) (howMany - 1) ++ [ even + 2 ]

        _ ->
            let
                top =
                    ceiling (toFloat points / toFloat howMany)
            in
            if howMany == 2 then
                [ top, points - top ]

            else
                top :: top :: split (points - 2 * top) (howMany - 2)


{-| How many words each turn gets, for everybody to end up there.
-}
turnSizes : Int -> List Int -> List Int
turnSizes went scores =
    let
        rounds =
            4

        howMany =
            List.length scores

        soFar team score turn =
            let
                along =
                    toFloat turn / toFloat rounds
            in
            round
                (toFloat score
                    * (if went /= 2 then
                        along

                       else if team == howMany - 1 then
                        along ^ 2

                       else
                        1 - (1 - along) ^ 1.7
                      )
                )
    in
    List.range 1 rounds
        |> List.concatMap (\turn -> List.indexedMap (\team score -> soFar team score turn - soFar team score (turn - 1)) scores)


{-| A whole game of Fishbowl, played up to its last word.
-}
nearlyOver : Options -> Night
nearlyOver chosen =
    let
        all =
            titleOptions chosen

        went =
            setting "went" all chosen

        night =
            fishbowlStarted all chosen 2 wordBank

        points =
            3 * wordsLeft night.room

        turn index size ( left, before ) =
            if left <= 1 then
                ( left, before )

            else
                let
                    ready =
                        startsTurn before

                    skips =
                        if modBy 3 index == 1 then
                            2

                        else
                            0

                    skipping =
                        List.foldl
                            (\_ one ->
                                wordInPlay one.room
                                    |> Maybe.map (\word -> one |> later 1500 |> does (phoneOf (giver one.room)) (Skip word))
                                    |> Maybe.withDefault one
                            )
                            ready
                            (List.range 1 skips)

                    got =
                        min size (left - 1)

                    after =
                        gets got 48000 skipping

                    remaining =
                        left - got
                in
                if remaining == 1 && got < size then
                    ( remaining, after )

                else
                    ( remaining, after |> later 7000 |> does screen EndTurn |> later 8000 )
    in
    turnSizes went (finalScores went points (List.length night.room.teamNames))
        |> List.indexedMap Tuple.pair
        |> List.foldl (\( index, size ) -> turn index size) ( points, night )
        |> Tuple.second
        |> (\end ->
                case playing end.room |> Maybe.map .stage of
                    Just Between ->
                        startsTurn end

                    _ ->
                        end
           )


{-| A few rounds of Things, with everybody caught. The first two people are the
ones to beat, and they judge the first two rounds.
-}
thingsNearlyOver : Options -> Night
thingsNearlyOver chosen =
    let
        all =
            titleOptions chosen

        started =
            gathered all chosen Things 3 |> does screen StartGame

        ids =
            Dict.keys started.room.players

        -- Who does the catching in each round. Everybody gets one, and the last
        -- of them gets the rest.
        rounds =
            case setting "went" all chosen of
                1 ->
                    [ [ 2 ], [ 3, 1 ], [ 2 ] ]

                2 ->
                    [ [ 2 ], [ 1 ], [ 1 ] ]

                3 ->
                    [ [ 2 ], [ 1 ] ]

                _ ->
                    [ [ 2 ], [ 3, 1 ] ]

        write id =
            does (phoneOf id) (InThings (Things.WriteAnswer id (List.drop id wordBank |> List.head |> Maybe.withDefault "Crouton")))

        catches night =
            case nextCatch night.room of
                Just ( who, card ) ->
                    does screen (InThings (Things.GuessedRight card who)) night

                Nothing ->
                    night

        takesTurn who =
            does screen (InThings (Things.SetTurn who)) >> catches

        round catchers night =
            List.foldl write (does screen (InThings (Things.PickPrompt "Things you shouldn't lick")) (does screen (InThings Things.ClaimJudge) night)) ids
                |> does screen (InThings Things.StartReading)
                |> (\reading -> List.foldl takesTurn reading catchers)
                |> (\reading -> List.foldl (\_ -> catches) reading ids)
    in
    case rounds of
        first :: others ->
            List.foldl (\catchers -> does screen (InThings Things.NextPrompt) >> round catchers) (round first started) others

        [] ->
            started


{-| Three clues for every team.
-}
deepNearlyOver : Options -> Night
deepNearlyOver chosen =
    let
        all =
            titleOptions chosen

        started =
            gathered all chosen DeepDown 3 |> does screen (SetFirstTo 30) |> does screen StartGame

        howMany =
            List.length started.room.teamNames

        clues =
            howMany * 3

        -- How far off each dive is, and whether the flashlight is right.
        plan number =
            let
                team =
                    modBy howMany number

                go =
                    number // howMany
            in
            case setting "went" all chosen of
                0 ->
                    ( if number == clues - 1 then
                        1

                      else
                        6
                    , False
                    )

                1 ->
                    if team == 0 then
                        ( 2, False )

                    else
                        ( 24, True )

                2 ->
                    if team == howMany - 1 then
                        ( [ 25, 2, 1 ] |> List.drop go |> List.head |> Maybe.withDefault 1, False )

                    else
                        ( [ 2, 12, 28 ] |> List.drop go |> List.head |> Maybe.withDefault 1, False )

                _ ->
                    ( 6, False )

        clue number night =
            let
                ( miss, right ) =
                    plan number
            in
            night |> does screen (InDeep Deep.NextClue) |> oneClue number { miss = miss, right = right }
    in
    List.foldl clue started (List.range 0 (clues - 1))


{-| One clue, from hiding to being found.
-}
oneClue : Int -> { miss : Int, right : Bool } -> Night -> Night
oneClue number { miss, right } night =
    let
        depth =
            30 + modBy 25 (number * 11)

        ids =
            divingTeam night.room
    in
    night
        |> does (phoneOf ids.hider) (InDeep Deep.ClaimHiding)
        |> fix (inDeep (\state -> { state | at = depth }))
        |> does (phoneOf ids.hider) (InDeep Deep.SaidIt)
        |> later (4000 + 3000 * modBy 5 number)
        |> does (phoneOf ids.diver) (InDeep (Deep.Dive (depth + miss)))
        -- They are above whoever dived, so up is the right way.
        |> does (phoneOf ids.bearer) (InDeep (Deep.Shine right))
