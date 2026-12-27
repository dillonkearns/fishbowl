module Frontend exposing (app, app_)

import Browser exposing (UrlRequest(..))
import Deep
import DeepView
import Dict
import Dive
import Duration
import Effect.Browser.Dom
import Effect.Browser.Events
import Effect.Browser.Navigation as Navigation
import Effect.Command as Command exposing (Command, FrontendOnly)
import Effect.Lamdera
import Effect.Subscription as Subscription exposing (Subscription)
import Effect.Task
import Effect.Time
import Finale
import Game exposing (Action(..), Clock(..))
import Lamdera
import Moments
import Ports
import Recap
import RoomView exposing (Moment(..), RoomView)
import Sounds exposing (Sound(..))
import Things
import ThingsView
import Types exposing (..)
import Url exposing (Url)
import View


type alias Model =
    FrontendModel


app =
    Effect.Lamdera.frontend Lamdera.sendToBackend app_


app_ =
    { init = init
    , update = update
    , updateFromBackend = updateFromBackend
    , view = View.view
    , subscriptions = subscriptions
    , onUrlChange = UrlChanged
    , onUrlRequest = UrlClicked
    }


init : Url -> Navigation.Key -> ( Model, Command FrontendOnly ToBackend FrontendMsg )
init url key =
    let
        ( model, effects ) =
            openUrl url (newPhone key (Url.toString { url | path = "", query = Nothing, fragment = Nothing }))

        -- Browsers let a page make a sound only once it has been touched, so a
        -- screen that comes back on its own says that it is silent.
        muted =
            model.watching
    in
    ( { model | muted = muted }
    , Command.batch [ performAll key effects, Effect.Task.perform Started Effect.Time.now ]
    )


newPhone : Navigation.Key -> String -> Model
newPhone key origin =
    { key = key
    , origin = origin
    , room = NoRoom
    , now = 0
    , serverAhead = 0
    , nameDraft = ""
    , creature = 0
    , codeDraft = ""
    , adding = False
    , watching = False
    , showHere = False
    , drafts = Dict.empty
    , answerDrafts = Dict.empty
    , promptDraft = ""
    , hostOpen = False
    , hostTab = NowTab
    , editing = Nothing
    , confirming = Nothing
    , shared = False
    , muted = False
    , arrivals = []
    , arrivalFrom = 0
    , audience = []
    , finaleFrom = Nothing
    , recap = Nothing
    , renaming = Nothing
    , aiming = Nothing
    , way = Nothing
    , diveFrom = Nothing
    , keepStill = False
    }


codeIn : Url -> Maybe String
codeIn url =
    case String.split "/" url.path |> List.filter ((/=) "") of
        [ code ] ->
            Just (String.toUpper code)

        _ ->
            Nothing


{-| The shared screen has its own link, so that it can be refreshed, bookmarked or
typed into a TV.
-}
roomLink : { screen : Bool } -> String -> String
roomLink { screen } code =
    if screen then
        "/" ++ code ++ "?screen"

    else
        "/" ++ code


isScreenLink : Url -> Bool
isScreenLink url =
    Maybe.map (String.split "&" >> List.member "screen") url.query |> Maybe.withDefault False


openFromUrl : Url -> RoomStatus
openFromUrl url =
    case codeIn url of
        Just "CREATURES" ->
            MeetingRegulars { inBowl = 12, times = 0 }

        Just code ->
            Opening code

        Nothing ->
            NoRoom


openUrl : Url -> Model -> ( Model, List Effect )
openUrl url model =
    case String.split "/" url.path |> List.filter ((/=) "") of
        "moments" :: slug ->
            ( { model | room = PlayingMoments (Moments.open simulated model (Moments.fromQuery (String.concat slug) (Maybe.withDefault "" url.query))) }
            , [ MeasureWindow ]
            )

        _ ->
            let
                next =
                    { model | room = openFromUrl url, watching = isScreenLink url }
            in
            ( next, openRoom next )



-- WHAT A PHONE ASKS FOR


{-| Things a phone wants done outside itself. They are plain data so that the
phones at /moments, which aren't real, can do the same things as real ones.
-}
type Effect
    = Send ToBackend
    | Play (List Sound)
    | KeepAwake Bool
    | Share String
    | GoTo String
    | Leave String
    | ShowLink String
    | MeasureWindow


performAll : Navigation.Key -> List Effect -> Command FrontendOnly ToBackend FrontendMsg
performAll key =
    List.map (perform key) >> Command.batch


perform : Navigation.Key -> Effect -> Command FrontendOnly ToBackend FrontendMsg
perform key effect =
    case effect of
        Send request ->
            Effect.Lamdera.sendToBackend request

        Play sounds ->
            Ports.play sounds

        KeepAwake on ->
            Ports.keepAwake on

        Share url ->
            Ports.share url

        GoTo url ->
            Navigation.pushUrl key url

        Leave url ->
            Navigation.load url

        ShowLink url ->
            Navigation.replaceUrl key url

        MeasureWindow ->
            Effect.Browser.Dom.getViewport
                |> Effect.Task.perform (\{ viewport } -> InMoments (MeasuredWindow (round viewport.width) (round viewport.height)))


{-| How the phones at /moments work: like this one, except that `Moments.elm` is
their server.
-}
simulated : Moments.App
simulated =
    let
        only ( model, effects ) =
            { model = model
            , actions =
                List.filterMap
                    (\effect ->
                        case effect of
                            Send (Do _ action) ->
                                Just action

                            _ ->
                                Nothing
                    )
                    effects
            , sounds =
                List.concatMap
                    (\effect ->
                        case effect of
                            Play sounds ->
                                sounds

                            _ ->
                                []
                    )
                    effects
            }
    in
    { newPhone = \model -> newPhone model.key model.origin
    , update = \msg model -> only (step msg model)
    , receive = \room now model -> only (receive room now model)
    }


subscriptions : Model -> Subscription FrontendOnly FrontendMsg
subscriptions model =
    Subscription.batch
        [ Ports.keepsStill KeepsStill
        , case model.room of
            PlayingMoments moments ->
                Subscription.batch
                    [ Effect.Browser.Events.onResize (\width height -> InMoments (MeasuredWindow width height))
                    , if moments.frozen then
                        Subscription.none

                      else
                        -- Time always passes here, since the script waits for it.
                        List.filterMap (.model >> pace) moments.phones
                            |> List.minimum
                            |> Maybe.withDefault 200
                            |> ticks
                    ]

            _ ->
                Maybe.map ticks (pace model) |> Maybe.withDefault Subscription.none
        ]


{-| How many milliseconds there can be between redraws, if anything is moving.
-}
pace : Model -> Maybe Float
pace model =
    if model.diveFrom /= Nothing then
        -- Things move across the whole screen, so every frame counts.
        Just 0

    else if View.runningUntil model /= Nothing || model.finaleFrom /= Nothing || model.recap /= Nothing || not (List.isEmpty model.arrivals) || not (List.isEmpty model.audience) then
        Just 50

    else
        Nothing


ticks : Float -> Subscription FrontendOnly FrontendMsg
ticks ms =
    if ms == 0 then
        Effect.Browser.Events.onAnimationFrame Ticked

    else
        Effect.Time.every (Duration.milliseconds ms) Ticked


update : FrontendMsg -> Model -> ( Model, Command FrontendOnly ToBackend FrontendMsg )
update msg model =
    let
        ( next, effects ) =
            case model.room of
                PlayingMoments moments ->
                    inMoments msg moments model

                _ ->
                    step msg model
    in
    ( next, performAll model.key effects )


inMoments : FrontendMsg -> Moments -> Model -> ( Model, List Effect )
inMoments msg moments model =
    let
        become ( next, sounds ) =
            ( { model | room = PlayingMoments next }
            , (if List.isEmpty sounds then
                []

               else
                [ Play (once sounds) ]
              )
                ++ (if Moments.toLink next == Moments.toLink moments || isTurning then
                        []

                    else
                        [ ShowLink (Moments.toLink next) ]
                   )
            )

        -- Every phone here makes the same sound at once, and one is plenty.
        once =
            List.foldr
                (\sound others ->
                    if List.member sound others then
                        others

                    else
                        sound :: others
                )
                []

        -- Browsers allow only so many new links at once, so wait until a slider is let go.
        isTurning =
            case msg of
                InMoments (TurnedOption _ _) ->
                    True

                _ ->
                    False
    in
    case msg of
        InMoments SettledOption ->
            ( model, [ ShowLink (Moments.toLink moments) ] )

        InMoments change ->
            become (Moments.update simulated model change moments)

        Ticked time ->
            become (Moments.tick simulated (Effect.Time.posixToMillis time) moments)

        UrlChanged url ->
            if url.path ++ (Maybe.map ((++) "?") url.query |> Maybe.withDefault "") == Moments.toLink moments then
                ( model, [] )

            else
                openUrl url model

        KeepsStill still ->
            ( { model | keepStill = still, room = PlayingMoments (Moments.keepStill still moments) }, [] )

        _ ->
            step msg model


step : FrontendMsg -> Model -> ( Model, List Effect )
step msg model =
    case msg of
        UrlClicked (Internal url) ->
            ( model, [ GoTo (Url.toString url) ] )

        UrlClicked (External url) ->
            ( model, [ Leave url ] )

        UrlChanged url ->
            if codeIn url == currentCode model then
                ( model, [] )

            else
                openUrl url { model | hostOpen = False, adding = False, showHere = False, drafts = Dict.empty, answerDrafts = Dict.empty, promptDraft = "" }

        Started time ->
            let
                now =
                    Effect.Time.posixToMillis time
            in
            ( { model | now = now, creature = modBy Game.emblemCount (now // 7) }, [] )

        Ticked time ->
            let
                ( next, sounds ) =
                    moveTo (Effect.Time.posixToMillis time) model
            in
            ( next, [ Play sounds ] )

        Received room time ->
            receive room (Effect.Time.posixToMillis time) model

        PressedCreateRoom ->
            ( model, [ Send CreateRoom ] )

        TypedCode code ->
            ( { model | codeDraft = String.filter Char.isAlpha code |> String.toUpper |> String.left 4 }, [] )

        PressedOpenCode ->
            if String.length model.codeDraft == 4 then
                ( model, [ GoTo ("/" ++ model.codeDraft) ] )

            else
                ( model, [] )

        TypedName name ->
            ( { model | nameDraft = String.left 20 name }, [] )

        ShowedOff creature ->
            case model.room of
                MeetingRegulars { times } ->
                    ( { model | room = MeetingRegulars { inBowl = creature, times = times + 1 } }, [] )

                _ ->
                    ( model, [] )

        PickedCreature creature ->
            ( { model | creature = creature }, [] )

        PressedJoin ->
            if String.trim model.nameDraft == "" then
                ( model, [] )

            else
                -- The form stays up until the server answers, so it keeps what was
                -- typed and picked. `Received` clears it for the next person.
                ( { model | adding = False }
                , ask (Join model.nameDraft (View.chosenCreature model)) model
                )

        PressedWatch ->
            becomeScreen True model |> Tuple.mapSecond ((::) (KeepAwake True))

        PressedShowHere ->
            ( { model | showHere = True }, [] )

        PressedAddPerson ->
            if model.watching then
                becomeScreen False { model | adding = True }

            else
                ( { model | adding = True }, [] )

        PressedCancelAdd ->
            ( { model | adding = False }, [] )

        TypedWord player index text ->
            ( { model | drafts = Dict.insert player (View.wordsFor player model |> List.indexedMap (replaceAt index text)) model.drafts }
            , ask (SetWord player index text) model
            )

        TypedPrompt text ->
            ( { model | promptDraft = text }, [] )

        TypedAnswer player text ->
            ( { model | answerDrafts = Dict.insert player text model.answerDrafts }, [] )

        PressedAnswer player ->
            case Dict.get player model.answerDrafts |> orElse (savedAnswer player model) of
                Just answer ->
                    -- The draft stays until the server has it, so a dropped
                    -- connection doesn't lose it.
                    ( model, ask (InThings (Things.WriteAnswer player answer)) model )

                Nothing ->
                    ( model, [] )

        PressedShare url ->
            ( { model | shared = True }, [ Share url ] )

        PressedMute ->
            ( { model | muted = not model.muted }
            , if model.muted then
                [ Play [ Pop ] ]

              else
                []
            )

        PressedRenameTeam team name ->
            ( { model | renaming = Just { team = team, name = name } }, [] )

        TypedTeamName name ->
            ( { model | renaming = Maybe.map (\r -> { r | name = String.left 20 name }) model.renaming }, [] )

        PressedSaveTeamName ->
            ( { model | renaming = Nothing }
            , case model.renaming of
                Just { team, name } ->
                    ask (RenameTeam team name) model

                Nothing ->
                    []
            )

        PressedHost ->
            ( { model | hostOpen = not model.hostOpen, confirming = Nothing, editing = Nothing }, [] )

        PickedHostTab tab ->
            ( { model | hostTab = tab, confirming = Nothing, editing = Nothing }, [] )

        PressedPerson player ->
            ( { model
                | confirming = Nothing
                , editing =
                    if model.editing == Just player then
                        Nothing

                    else
                        Just player
              }
            , []
            )

        Asked action ->
            ( { model | confirming = Just action }, [] )

        Did action ->
            ( { model
                | confirming = Nothing
                , adding =
                    case action of
                        CarryOnAs _ ->
                            False

                        _ ->
                            model.adding
              }
            , ask action model
            )

        ChangedMind ->
            ( { model | confirming = Nothing }, [] )

        PressedSkipTitles ->
            ( { model | finaleFrom = Nothing }, [] )

        PressedSkipRecap ->
            ( { model | recap = Nothing }, [] )

        GrabbedDepth { to, at } ->
            ( { model | aiming = Just { to = to, held = True, sent = at } }
            , ask (InDeep (Deep.Aim { to = to, grabbed = True })) model
            )

        DraggedDepth { to, at } ->
            case model.aiming of
                Just aiming ->
                    if not aiming.held || aiming.to == to then
                        ( model, [] )

                    else if at - aiming.sent < aimEveryMs then
                        -- The other phones hear about it soon enough.
                        ( { model | aiming = Just { aiming | to = to } }, [] )

                    else
                        ( { model | aiming = Just { aiming | to = to, sent = at } }
                        , ask (InDeep (Deep.Aim { to = to, grabbed = False })) model
                        )

                Nothing ->
                    ( model, [] )

        LetGoOfDepth ->
            case model.aiming of
                Just aiming ->
                    if aiming.held then
                        ( { model | aiming = Just { aiming | held = False } }
                        , ask (InDeep (Deep.Aim { to = aiming.to, grabbed = False })) model
                        )

                    else
                        ( model, [] )

                Nothing ->
                    ( model, [] )

        NudgedDepth to ->
            ( { model | aiming = Just { to = to, held = False, sent = 0 } }
            , ask (InDeep (Deep.Aim { to = to, grabbed = False })) model
            )

        PointedFlashlight up ->
            ( { model | way = Just up }, [] )

        KeepsStill still ->
            ( { model | keepStill = still }, [] )

        InMoments _ ->
            ( model, [] )


{-| Often enough for a finger dragging on one phone to look alive on the others.
-}
aimEveryMs : Float
aimEveryMs =
    120


{-| Let time pass on this phone, and say what should be heard on the way. Every
change to `now` goes through here, so no moment is skipped.
-}
moveTo : Int -> Model -> ( Model, List Sound )
moveTo now model =
    let
        welcomed =
            now - model.arrivalFrom >= arrivalMs

        ( finaleFrom, titleSounds ) =
            case ( model.room, model.finaleFrom ) of
                ( InRoom room, Just from ) ->
                    ( if Finale.isDone { from = from, now = now } room then
                        Nothing

                      else
                        Just from
                    , if isSharedScreen model && not model.muted then
                        Finale.sounds { from = from, before = model.now, now = now } room

                      else
                        []
                    )

                _ ->
                    ( Nothing, [] )

        ( recap, recapSounds ) =
            case ( model.room, model.recap ) of
                ( InRoom room, Just { from, about } ) ->
                    ( if Recap.momentAfter (now - from) room about == Recap.Done then
                        Nothing

                      else
                        model.recap
                    , if isSharedScreen model && not model.muted then
                        Recap.sounds { from = from, before = model.now, now = now } room about

                      else
                        []
                    )

                _ ->
                    ( Nothing, [] )

        ( diveFrom, diveSounds ) =
            case ( model.room, model.diveFrom ) of
                ( InRoom room, Just from ) ->
                    let
                        passed =
                            { before = toFloat (model.now - from), now = toFloat (now - from) }

                        heard sounds =
                            if isSharedScreen model && not model.muted then
                                sounds passed

                            else
                                []

                        until end =
                            if passed.now < end then
                                Just from

                            else
                                Nothing
                    in
                    case Maybe.map (\deep -> ( deep.moment, deep.last )) room.deep of
                        Just ( DeepView.Lighting _, _ ) ->
                            ( until Dive.dropMs, heard Dive.dropSounds )

                        Just ( DeepView.Revealed, Just { dive, at, up } ) ->
                            ( until (Dive.search { dive = dive, at = at, up = up }).end
                            , heard (Dive.searchSounds { dive = dive, at = at, up = up })
                            )

                        _ ->
                            ( Nothing, [] )

                _ ->
                    ( Nothing, [] )

        next =
            { model
                | now = now
                , diveFrom = diveFrom
                , arrivals =
                    if welcomed then
                        List.drop 1 model.arrivals

                    else
                        model.arrivals
                , arrivalFrom =
                    if welcomed then
                        now

                    else
                        model.arrivalFrom
                , audience = List.filter (\one -> now - one.from < audienceMs) model.audience
                , finaleFrom = finaleFrom
                , recap = recap
            }
    in
    ( next, clockSounds model next ++ titleSounds ++ recapSounds ++ diveSounds )


{-| A tick for each of the last five seconds, then time up. Changing the clock
itself makes no sound.
-}
clockSounds : Model -> Model -> List Sound
clockSounds before after =
    case ( View.runningUntil before, View.runningUntil after ) of
        ( Just oldEnd, Just end ) ->
            let
                was =
                    View.secondsUntil end before

                is =
                    View.secondsUntil end after
            in
            if oldEnd /= end || after.muted || is >= was then
                []

            else if is == 0 then
                -- The phone giving clues plays it too, since it is the one
                -- being looked at.
                if isSharedScreen after || View.givingClues after then
                    [ TimesUp ]

                else
                    []

            else if is <= 5 && isSharedScreen after then
                [ Tick ]

            else
                []

        _ ->
            []


{-| How far the server's clock is ahead of this phone's. Every message arrives a
little late, which makes the server look further behind than it is, so the
quickest message so far is the one to trust. Following each new message instead
would push the clock around whenever one was slow.

A much lower answer means this phone's own clock was changed.

-}
betterServerAhead : Int -> Int -> Int
betterServerAhead best latest =
    if latest < best - clockChangedMs then
        latest

    else
        max best latest


clockChangedMs : Int
clockChangedMs =
    5000


receive : RoomView -> Int -> Model -> ( Model, List Effect )
receive room now asItWas =
    let
        -- Time that passed before this message still gets its sounds.
        ( model, soundsSoFar ) =
            moveTo now asItWas

        finished =
            List.filter .finalized room.mine |> List.map .id

        before =
            case model.room of
                InRoom old ->
                    if old.code == room.code then
                        Just old

                    else
                        Nothing

                _ ->
                    Nothing

        shared =
            isSharedScreen { model | room = InRoom room }

        joined =
            case before of
                Just old ->
                    List.length room.mine > List.length old.mine

                Nothing ->
                    False

        newcomers =
            case ( before, shared && RoomView.inLobby room ) of
                ( Just old, True ) ->
                    List.map .id room.people
                        |> List.filter (\id -> not (List.any (\person -> person.id == id) old.people))

                _ ->
                    []

        -- Only the latest few, in case this screen was away for a while.
        arrivals =
            if shared && RoomView.inLobby room then
                model.arrivals ++ List.drop (List.length newcomers - 3) newcomers

            else
                []

        -- In the lobby they do it in their tanks.
        audience =
            case ( before, RoomView.inLobby room ) of
                ( Just old, False ) ->
                    let
                        poppedUp =
                            List.filter (\person -> List.any (\was -> was.id == person.id && was.shows < person.shows) old.people) room.people
                                |> List.map .id
                                |> List.take 3
                    in
                    List.filter (\one -> not (List.member one.player poppedUp)) model.audience
                        ++ List.map (\id -> { player = id, from = now }) poppedUp

                _ ->
                    []

        stage =
            Maybe.map (\deep -> ( deep.clue, deep.moment ))

        moves =
            case ( Maybe.andThen .deep before, room.deep ) of
                ( Just was, Just is ) ->
                    if was.clue /= is.clue then
                        False

                    else
                        case ( was.moment, is.moment ) of
                            ( DeepView.Choosing _, DeepView.Lighting _ ) ->
                                True

                            ( DeepView.Lighting _, DeepView.Revealed ) ->
                                True

                            _ ->
                                False

                _ ->
                    False

        stayed =
            stage room.deep == stage (Maybe.andThen .deep before)

        next =
            { model
                | room = InRoom room
                , aiming =
                    case Maybe.map .moment room.deep of
                        Just (DeepView.Choosing { aim }) ->
                            case model.aiming of
                                Just aiming ->
                                    if not aiming.held && aiming.to == aim then
                                        Nothing

                                    else
                                        Just aiming

                                Nothing ->
                                    Nothing

                        _ ->
                            Nothing
                , way =
                    case Maybe.map .moment room.deep of
                        Just (DeepView.Lighting _) ->
                            model.way

                        _ ->
                            Nothing
                , diveFrom =
                    if moves && not model.keepStill then
                        Just now

                    else if stayed then
                        model.diveFrom

                    else
                        Nothing
                , serverAhead =
                    if before == Nothing then
                        room.serverNow - now

                    else
                        betterServerAhead model.serverAhead (room.serverNow - now)
                , nameDraft =
                    if joined then
                        ""

                    else
                        model.nameDraft
                , creature =
                    if joined then
                        modBy Game.emblemCount (model.creature + 5)

                    else
                        model.creature
                , showHere = model.showHere && not (isOver room || RoomView.inLobby room)
                , arrivals = arrivals
                , audience = audience
                , arrivalFrom =
                    if List.isEmpty model.arrivals then
                        now

                    else
                        model.arrivalFrom
                , finaleFrom =
                    if not (isOver room) then
                        Nothing

                    else if Maybe.map isOver before == Just False then
                        Just now

                    else
                        model.finaleFrom
                , recap =
                    case Maybe.andThen (\old -> Recap.begins old room) before of
                        Just about ->
                            Just { from = now, about = about }

                        Nothing ->
                            if Recap.goesOn room then
                                model.recap

                            else
                                Nothing
                , renaming =
                    if RoomView.inLobby room then
                        model.renaming

                    else
                        Nothing
                , drafts =
                    if room.game == Nothing && wordSetOf model.room == Just room.wordSet then
                        Dict.filter (\id _ -> not (List.member id finished)) model.drafts

                    else
                        Dict.empty

                -- Each of these belongs to one step of Things.
                , answerDrafts =
                    if promptInPlay (InRoom room) == promptInPlay model.room then
                        -- Whatever is left is what somebody hadn't dropped in yet.
                        Dict.filter (\id _ -> not (List.member id (answered room))) model.answerDrafts

                    else
                        Dict.empty
                , promptDraft =
                    case Maybe.map .moment room.things of
                        Just (ThingsView.ChoosingPrompt _) ->
                            model.promptDraft

                        _ ->
                            ""
            }
    in
    ( next
    , List.concat
        [ [ Play (soundsSoFar ++ clockSounds model next) ]
        , [ KeepAwake (shouldStayAwake model.watching room) ]
        , case ( before, model.muted ) of
            ( Just old, False ) ->
                [ Play
                    (Sounds.between { shared = shared } old room
                        ++ (case ( shared && moves && model.keepStill, Maybe.map .moment room.deep, Maybe.andThen .last room.deep ) of
                                ( True, Just DeepView.Revealed, Just last ) ->
                                    [ Found { perfect = last.points == 4 } ]

                                _ ->
                                    []
                           )
                    )
                ]

            _ ->
                []
        , if currentCode model == Just room.code && model.room /= NoRoom then
            []

          else
            [ GoTo ("/" ++ room.code) ]
        ]
    )


orElse : Maybe a -> Maybe a -> Maybe a
orElse second first =
    if first == Nothing then
        second

    else
        first


wordSetOf : RoomStatus -> Maybe Int
wordSetOf status =
    case status of
        InRoom room ->
            Just room.wordSet

        _ ->
            Nothing


{-| Who on this phone has dropped their answer in.
-}
answered : RoomView -> List Game.PlayerId
answered room =
    case Maybe.map .moment room.things of
        Just (ThingsView.WritingAnswers { mine }) ->
            List.filter .done mine |> List.map .id

        _ ->
            []


{-| A phone that was asleep can go straight from one prompt to the next, so it
isn't enough to know that people are writing. The prompt is still in play while
its answers are read, because the host can go back to let somebody finish.
-}
promptInPlay : RoomStatus -> Maybe ( Int, String )
promptInPlay status =
    case status of
        InRoom room ->
            case room.things of
                Just things ->
                    case things.moment of
                        ThingsView.WritingAnswers { prompt } ->
                            Just ( things.round, prompt )

                        ThingsView.ReadingAnswers { prompt } ->
                            Just ( things.round, prompt )

                        _ ->
                            Nothing

                Nothing ->
                    Nothing

        _ ->
            Nothing


savedAnswer : Game.PlayerId -> Model -> Maybe String
savedAnswer player model =
    case model.room of
        InRoom room ->
            case Maybe.map .moment room.things of
                Just (ThingsView.WritingAnswers writing) ->
                    List.filter (\mine -> mine.id == player) writing.mine |> List.head |> Maybe.map .text

                _ ->
                    Nothing

        _ ->
            Nothing


isSharedScreen : Model -> Bool
isSharedScreen model =
    case model.room of
        InRoom room ->
            View.isSharedScreen model room

        _ ->
            False


isOver : RoomView -> Bool
isOver room =
    Maybe.map .moment room.game == Just GameOver || Maybe.map .moment room.things == Just ThingsView.GameOver || Maybe.map .moment room.deep == Just DeepView.GameOver


{-| How long somebody new gets on the shared screen.
-}
arrivalMs : Int
arrivalMs =
    2600


{-| How long a creature shows off for. The `peek` movement takes this long too.
-}
audienceMs : Int
audienceMs =
    2400


replaceAt : Int -> a -> Int -> a -> a
replaceAt index new i old =
    if i == index then
        new

    else
        old


currentCode : Model -> Maybe String
currentCode model =
    case model.room of
        NoRoom ->
            Nothing

        Opening code ->
            Just code

        Missing code ->
            Just code

        InRoom room ->
            Just room.code

        MeetingRegulars _ ->
            Nothing

        PlayingMoments _ ->
            Nothing


{-| Start or stop being the shared screen, and remember it in the link.
-}
becomeScreen : Bool -> Model -> ( Model, List Effect )
becomeScreen screen model =
    let
        next =
            { model | watching = screen }
    in
    ( next
    , openRoom next
        ++ (case currentCode model of
                Just code ->
                    [ ShowLink (roomLink { screen = screen } code) ]

                Nothing ->
                    []
           )
    )


{-| Ask for the room this phone is showing, and say if it's the screen that
everybody looks at.
-}
openRoom : Model -> List Effect
openRoom model =
    case currentCode model of
        Just code ->
            [ Send
                (if model.watching then
                    ShowRoom code

                 else
                    OpenRoom code
                )
            ]

        Nothing ->
            []


ask : Action -> Model -> List Effect
ask action model =
    case model.room of
        InRoom room ->
            [ Send (Do room.code action) ]

        _ ->
            []


{-| Screens that people look at stay on. Everyone else's phone can sleep.
-}
shouldStayAwake : Bool -> RoomView -> Bool
shouldStayAwake watching room =
    let
        givingClues =
            case Maybe.map .moment room.game of
                Just (GettingReady turn) ->
                    turn.mine

                Just (Guessing turn) ->
                    turn.mine

                Just (BetweenRounds turn) ->
                    turn.mine

                _ ->
                    False
    in
    room.isHost || watching || givingClues || (Maybe.map .judgeHere room.things == Just True) || (Maybe.andThen .secret room.deep /= Nothing)


updateFromBackend : ToFrontend -> Model -> ( Model, Command FrontendOnly ToBackend FrontendMsg )
updateFromBackend msg model =
    case msg of
        Hello ->
            ( model
            , performAll model.key (openRoom model)
            )

        RoomIs room ->
            ( model, Effect.Task.perform (Received room) Effect.Time.now )

        NoSuchRoom code ->
            ( { model | room = Missing code }, Command.none )
