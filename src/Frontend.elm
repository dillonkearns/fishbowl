module Frontend exposing (app, app_)

import Browser exposing (UrlRequest(..))
import Dict
import Duration
import Effect.Browser.Navigation as Navigation
import Effect.Command as Command exposing (Command, FrontendOnly)
import Effect.Lamdera
import Effect.Subscription as Subscription exposing (Subscription)
import Effect.Task
import Effect.Time
import Finale
import Game exposing (Action(..), Clock(..))
import Lamdera
import Ports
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
        ( room, open ) =
            openFromUrl url
    in
    ( { key = key
      , origin = Url.toString { url | path = "", query = Nothing, fragment = Nothing }
      , room = room
      , now = 0
      , serverAhead = 0
      , nameDraft = ""
      , creature = 0
      , codeDraft = ""
      , adding = False
      , watching = False
      , drafts = Dict.empty
      , answerDrafts = Dict.empty
      , promptDraft = ""
      , openAnswer = Nothing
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
      , renaming = Nothing
      }
    , Command.batch [ open, Effect.Task.perform Started Effect.Time.now ]
    )


codeIn : Url -> Maybe String
codeIn url =
    case String.split "/" url.path |> List.filter ((/=) "") of
        [ code ] ->
            Just (String.toUpper code)

        _ ->
            Nothing


openFromUrl : Url -> ( RoomStatus, Command FrontendOnly ToBackend FrontendMsg )
openFromUrl url =
    case codeIn url of
        Just "CREATURES" ->
            ( MeetingRegulars { inBowl = 12, times = 0 }, Command.none )

        Just code ->
            ( Opening code, Effect.Lamdera.sendToBackend (OpenRoom code) )

        Nothing ->
            ( NoRoom, Command.none )


subscriptions : Model -> Subscription FrontendOnly FrontendMsg
subscriptions model =
    if View.runningUntil model /= Nothing || model.finaleFrom /= Nothing || not (List.isEmpty model.arrivals) || not (List.isEmpty model.audience) then
        Effect.Time.every (Duration.milliseconds 50) Ticked

    else
        Subscription.none


update : FrontendMsg -> Model -> ( Model, Command FrontendOnly ToBackend FrontendMsg )
update msg model =
    case msg of
        UrlClicked (Internal url) ->
            ( model, Navigation.pushUrl model.key (Url.toString url) )

        UrlClicked (External url) ->
            ( model, Navigation.load url )

        UrlChanged url ->
            if codeIn url == currentCode model then
                ( model, Command.none )

            else
                let
                    ( room, open ) =
                        openFromUrl url
                in
                ( { model | room = room, hostOpen = False, adding = False, watching = False, drafts = Dict.empty, answerDrafts = Dict.empty, promptDraft = "", openAnswer = Nothing }, open )

        Started time ->
            let
                now =
                    Effect.Time.posixToMillis time
            in
            ( { model | now = now, creature = modBy Game.emblemCount (now // 7) }, Command.none )

        Ticked time ->
            let
                ( next, sounds ) =
                    moveTo (Effect.Time.posixToMillis time) model
            in
            ( next, Ports.play sounds )

        Received room time ->
            receive room (Effect.Time.posixToMillis time) model

        PressedCreateRoom ->
            ( model, Effect.Lamdera.sendToBackend CreateRoom )

        TypedCode code ->
            ( { model | codeDraft = String.filter Char.isAlpha code |> String.toUpper |> String.left 4 }, Command.none )

        PressedOpenCode ->
            if String.length model.codeDraft == 4 then
                ( model, Navigation.pushUrl model.key ("/" ++ model.codeDraft) )

            else
                ( model, Command.none )

        TypedName name ->
            ( { model | nameDraft = String.left 20 name }, Command.none )

        ShowedOff creature ->
            case model.room of
                MeetingRegulars { times } ->
                    ( { model | room = MeetingRegulars { inBowl = creature, times = times + 1 } }, Command.none )

                _ ->
                    ( model, Command.none )

        PickedCreature creature ->
            ( { model | creature = creature }, Command.none )

        PressedJoin ->
            if String.trim model.nameDraft == "" then
                ( model, Command.none )

            else
                -- The form stays up until the server answers, so it keeps what was
                -- typed and picked. `Received` clears it for the next person.
                ( { model | adding = False }
                , ask (Join model.nameDraft (View.chosenCreature model)) model
                )

        PressedWatch ->
            ( { model | watching = True }, Ports.keepAwake True )

        PressedAddPerson ->
            ( { model | adding = True, watching = False }, Command.none )

        PressedCancelAdd ->
            ( { model | adding = False }, Command.none )

        TypedWord player index text ->
            ( { model | drafts = Dict.insert player (View.wordsFor player model |> List.indexedMap (replaceAt index text)) model.drafts }
            , ask (SetWord player index text) model
            )

        TypedPrompt text ->
            ( { model | promptDraft = text }, Command.none )

        TypedAnswer player text ->
            ( { model | answerDrafts = Dict.insert player text model.answerDrafts }, Command.none )

        PressedAnswer player ->
            case Dict.get player model.answerDrafts |> orElse (savedAnswer player model) of
                Just answer ->
                    -- The draft stays until the server has it, so a dropped
                    -- connection doesn't lose it.
                    ( model, ask (InThings (Things.WriteAnswer player answer)) model )

                Nothing ->
                    ( model, Command.none )

        PressedAnswerCard card ->
            ( { model
                | openAnswer =
                    if model.openAnswer == Just card then
                        Nothing

                    else
                        Just card
              }
            , Command.none
            )

        PressedShare url ->
            ( { model | shared = True }, Ports.share url )

        PressedMute ->
            ( { model | muted = not model.muted }
            , if model.muted then
                Ports.play [ Pop ]

              else
                Command.none
            )

        PressedRenameTeam team name ->
            ( { model | renaming = Just { team = team, name = name } }, Command.none )

        TypedTeamName name ->
            ( { model | renaming = Maybe.map (\r -> { r | name = String.left 20 name }) model.renaming }, Command.none )

        PressedSaveTeamName ->
            ( { model | renaming = Nothing }
            , case model.renaming of
                Just { team, name } ->
                    ask (RenameTeam team name) model

                Nothing ->
                    Command.none
            )

        PressedHost ->
            ( { model | hostOpen = not model.hostOpen, confirming = Nothing, editing = Nothing }, Command.none )

        PickedHostTab tab ->
            ( { model | hostTab = tab, confirming = Nothing, editing = Nothing }, Command.none )

        PressedPerson player ->
            ( { model
                | confirming = Nothing
                , editing =
                    if model.editing == Just player then
                        Nothing

                    else
                        Just player
              }
            , Command.none
            )

        Asked action ->
            ( { model | confirming = Just action }, Command.none )

        Did action ->
            ( { model
                | confirming = Nothing
                , openAnswer =
                    case action of
                        InThings (Things.Award _ _) ->
                            Nothing

                        _ ->
                            model.openAnswer
              }
            , ask action model
            )

        ChangedMind ->
            ( { model | confirming = Nothing }, Command.none )

        PressedSkipTitles ->
            ( { model | finaleFrom = Nothing }, Command.none )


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

        next =
            { model
                | now = now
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
            }
    in
    ( next, clockSounds model next ++ titleSounds )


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


receive : RoomView -> Int -> Model -> ( Model, Command FrontendOnly ToBackend FrontendMsg )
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
            case ( before, shared && inLobby room ) of
                ( Just old, True ) ->
                    List.map .id room.people
                        |> List.filter (\id -> not (List.any (\person -> person.id == id) old.people))

                _ ->
                    []

        -- Only the latest few, in case this screen was away for a while.
        arrivals =
            if shared && inLobby room then
                model.arrivals ++ List.drop (List.length newcomers - 3) newcomers

            else
                []

        -- In the lobby they do it in their tanks.
        audience =
            case ( before, inLobby room ) of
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

        next =
            { model
                | room = InRoom room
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
                , renaming =
                    if inLobby room then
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
                    if promptBeingAnswered (InRoom room) == promptBeingAnswered model.room then
                        model.answerDrafts

                    else
                        Dict.empty
                , promptDraft =
                    case Maybe.map .moment room.things of
                        Just (ThingsView.ChoosingPrompt _) ->
                            model.promptDraft

                        _ ->
                            ""
                , openAnswer =
                    case Maybe.map .moment room.things of
                        Just (ThingsView.ReadingAnswers _) ->
                            model.openAnswer

                        _ ->
                            Nothing
            }
    in
    ( next
    , Command.batch
        [ Ports.play (soundsSoFar ++ clockSounds model next)
        , Ports.keepAwake (shouldStayAwake model.watching room)
        , case ( before, model.muted ) of
            ( Just old, False ) ->
                Ports.play (Sounds.between { shared = shared } old room)

            _ ->
                Command.none
        , if currentCode model == Just room.code && model.room /= NoRoom then
            Command.none

          else
            Navigation.pushUrl model.key ("/" ++ room.code)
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


{-| A phone that was asleep can go straight from one prompt to the next, so it
isn't enough to know that people are writing.
-}
promptBeingAnswered : RoomStatus -> Maybe ( Int, String )
promptBeingAnswered status =
    case status of
        InRoom room ->
            case room.things of
                Just things ->
                    case things.moment of
                        ThingsView.WritingAnswers { prompt } ->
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


{-| The screen everybody looks at, and listens to.
-}
isSharedScreen : Model -> Bool
isSharedScreen model =
    case model.room of
        InRoom room ->
            room.isHost || model.watching

        _ ->
            False


inLobby : RoomView -> Bool
inLobby room =
    room.game == Nothing && room.things == Nothing


isOver : RoomView -> Bool
isOver room =
    Maybe.map .moment room.game == Just GameOver || Maybe.map .moment room.things == Just ThingsView.GameOver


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


ask : Action -> Model -> Command FrontendOnly ToBackend FrontendMsg
ask action model =
    case model.room of
        InRoom room ->
            Effect.Lamdera.sendToBackend (Do room.code action)

        _ ->
            Command.none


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
    room.isHost || watching || givingClues || (Maybe.map .judgeHere room.things == Just True)


updateFromBackend : ToFrontend -> Model -> ( Model, Command FrontendOnly ToBackend FrontendMsg )
updateFromBackend msg model =
    case msg of
        Hello ->
            ( model
            , case currentCode model of
                Just code ->
                    Effect.Lamdera.sendToBackend (OpenRoom code)

                Nothing ->
                    Command.none
            )

        RoomIs room ->
            ( model, Effect.Task.perform (Received room) Effect.Time.now )

        NoSuchRoom code ->
            ( { model | room = Missing code }, Command.none )
