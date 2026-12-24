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
import Game exposing (Action(..), Clock(..))
import Lamdera
import Ports
import RoomView exposing (Moment(..), RoomView)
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
    case View.runningUntil model of
        Just _ ->
            Effect.Time.every (Duration.milliseconds 100) Ticked

        Nothing ->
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
                now =
                    Effect.Time.posixToMillis time

                rangOut =
                    case View.runningUntil model of
                        Just end ->
                            model.now + model.serverAhead < end && now + model.serverAhead >= end

                        Nothing ->
                            False
            in
            ( { model | now = now }
            , if rangOut then
                Ports.buzz

              else
                Command.none
            )

        Received room time ->
            let
                now =
                    Effect.Time.posixToMillis time

                finished =
                    List.filter .finalized room.mine |> List.map .id
            in
            ( { model
                | room = InRoom room
                , now = now
                , serverAhead = room.serverNow - now
                , drafts =
                    if room.game == Nothing then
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
            , Command.batch
                [ Ports.keepAwake (shouldStayAwake model.watching room)
                , if currentCode model == Just room.code && model.room /= NoRoom then
                    Command.none

                  else
                    Navigation.pushUrl model.key ("/" ++ room.code)
                ]
            )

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
                ( { model | nameDraft = "", adding = False, creature = modBy Game.emblemCount (model.creature + 5) }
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


orElse : Maybe a -> Maybe a -> Maybe a
orElse second first =
    if first == Nothing then
        second

    else
        first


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
