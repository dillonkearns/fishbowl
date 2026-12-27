module Backend exposing (app, app_)

import Dict exposing (Dict)
import Duration
import Effect.Command as Command exposing (BackendOnly, Command)
import Effect.Lamdera exposing (ClientId, SessionId)
import Effect.Subscription as Subscription exposing (Subscription)
import Effect.Task
import Effect.Time
import Game exposing (Room)
import Lamdera
import Random
import RoomView
import Set exposing (Set)
import Types exposing (..)


type alias Model =
    BackendModel


app =
    Effect.Lamdera.backend Lamdera.broadcast Lamdera.sendToFrontend app_


app_ =
    { init = init
    , update = update
    , updateFromFrontend = updateFromFrontend
    , subscriptions = subscriptions
    }


init : ( Model, Command BackendOnly ToFrontend BackendMsg )
init =
    ( { rooms = Dict.empty, phones = Dict.empty, roomsMade = 0 }, Command.none )


subscriptions : Model -> Subscription BackendOnly BackendMsg
subscriptions model =
    Subscription.batch
        [ Effect.Lamdera.onConnect Connected
        , Effect.Lamdera.onDisconnect Disconnected
        , if List.any Game.isRunning (Dict.values model.rooms) then
            Effect.Time.every (Duration.milliseconds 250) CheckedClocks

          else
            Subscription.none
        ]


updateFromFrontend : SessionId -> ClientId -> ToBackend -> Model -> ( Model, Command BackendOnly ToFrontend BackendMsg )
updateFromFrontend session client request model =
    -- Hearing from a phone is proof that it is connected.
    ( { model
        | phones =
            Dict.update (Effect.Lamdera.clientIdToString client)
                (Maybe.withDefault { session = Effect.Lamdera.sessionIdToString session, room = Nothing, screen = False } >> Just)
                model.phones
      }
    , Effect.Task.perform (GotRequest session client request) Effect.Time.now
    )


update : BackendMsg -> Model -> ( Model, Command BackendOnly ToFrontend BackendMsg )
update msg model =
    case msg of
        Connected session client ->
            ( { model
                | phones =
                    Dict.insert (Effect.Lamdera.clientIdToString client)
                        { session = Effect.Lamdera.sessionIdToString session, room = Nothing, screen = False }
                        model.phones
              }
              -- The phone answers with the room it is showing. This is also how a
              -- phone that went to sleep catches up when it wakes.
            , Effect.Lamdera.sendToFrontend client Hello
            )

        Disconnected _ client ->
            let
                id =
                    Effect.Lamdera.clientIdToString client

                left =
                    { model | phones = Dict.remove id model.phones }
            in
            ( left, refreshPresence (Dict.get id model.phones |> Maybe.andThen .room) )

        CheckedClocks time ->
            let
                now =
                    Effect.Time.posixToMillis time

                ticked =
                    Dict.map (\_ room -> Game.tick now room) model.rooms

                changed =
                    Dict.filter (\code room -> Dict.get code model.rooms /= Just room) ticked

                next =
                    { model | rooms = ticked }
            in
            ( next, Dict.values changed |> List.map (tellRoom now next) |> Command.batch )

        GotRequest session client request time ->
            handle (Effect.Time.posixToMillis time) (Effect.Lamdera.sessionIdToString session) client request model

        SomebodyLeft code time ->
            ( model
            , Dict.get code model.rooms
                |> Maybe.map (tellRoom (Effect.Time.posixToMillis time) model)
                |> Maybe.withDefault Command.none
            )


handle : Int -> String -> ClientId -> ToBackend -> Model -> ( Model, Command BackendOnly ToFrontend BackendMsg )
handle now session client request model =
    case request of
        CreateRoom ->
            let
                room =
                    Game.newRoom { code = freshCode now model, now = now, session = session }

                next =
                    { model
                        | rooms = Dict.insert room.code room (forgetOldRooms now model.rooms)
                        , roomsMade = model.roomsMade + 1
                    }
                        |> enter session client room.code
                        |> isScreen False client
            in
            ( next, tellRoom now next room )

        OpenRoom code ->
            open { screen = False } now session client (String.toUpper code) model

        ShowRoom code ->
            open { screen = True } now session client (String.toUpper code) model

        Do code action ->
            case Dict.get code model.rooms of
                Just room ->
                    let
                        here =
                            sessionsIn code model

                        changed =
                            Game.apply
                                { now = now
                                , session = session
                                , hostHere = not (Set.isEmpty (Set.intersect here room.hosts))
                                , here = Set.toList here
                                }
                                action
                                room

                        next =
                            { model | rooms = Dict.insert code changed model.rooms }
                                |> enter session client code
                    in
                    ( next, tellRoom now next changed )

                Nothing ->
                    ( model, Effect.Lamdera.sendToFrontend client (NoSuchRoom code) )


open : { screen : Bool } -> Int -> String -> ClientId -> String -> Model -> ( Model, Command BackendOnly ToFrontend BackendMsg )
open { screen } now session client code model =
    case Dict.get code model.rooms of
        Just room ->
            let
                next =
                    enter session client code model |> isScreen screen client
            in
            ( next, tellRoom now next room )

        Nothing ->
            ( model, Effect.Lamdera.sendToFrontend client (NoSuchRoom code) )


isScreen : Bool -> ClientId -> Model -> Model
isScreen screen client model =
    { model | phones = Dict.update (Effect.Lamdera.clientIdToString client) (Maybe.map (\phone -> { phone | screen = screen })) model.phones }


{-| Only for a phone that is still connected. A request can be handled just after
its phone has dropped, and putting it back would leave it in the room for good. If
it was the host's, nobody could ever take over.
-}
enter : String -> ClientId -> String -> Model -> Model
enter session client code model =
    { model
        | phones =
            Dict.update (Effect.Lamdera.clientIdToString client)
                (Maybe.map (\phone -> { phone | session = session, room = Just code }))
                model.phones
    }


sessionsIn : String -> Model -> Set String
sessionsIn code model =
    Dict.values model.phones
        |> List.filter (\phone -> phone.room == Just code)
        |> List.map .session
        |> Set.fromList


{-| Send every phone in the room its own view of it.
-}
tellRoom : Int -> Model -> Room -> Command BackendOnly ToFrontend BackendMsg
tellRoom now model room =
    let
        here =
            sessionsIn room.code model

        sharedScreen =
            List.any (\phone -> phone.screen && phone.room == Just room.code) (Dict.values model.phones)
    in
    Dict.toList model.phones
        |> List.filter (\( _, phone ) -> phone.room == Just room.code)
        |> List.map
            (\( client, phone ) ->
                Effect.Lamdera.sendToFrontend
                    (Effect.Lamdera.clientIdFromString client)
                    (RoomIs (RoomView.forPhone { now = now, session = phone.session, here = here, sharedScreen = sharedScreen } room))
            )
        |> Command.batch


{-| Someone left: tell the remaining phones, once we know what time it is.
-}
refreshPresence : Maybe String -> Command BackendOnly ToFrontend BackendMsg
refreshPresence maybeCode =
    case maybeCode of
        Just code ->
            Effect.Task.perform (SomebodyLeft code) Effect.Time.now

        Nothing ->
            Command.none


{-| Four letters that are easy to read aloud: no vowels, so no accidental words,
and none that look like digits.
-}
freshCode : Int -> Model -> String
freshCode now model =
    let
        letter =
            Random.uniform 'B' (String.toList "CDFGHJKMNPQRTVWXYZ")

        attempt seed =
            let
                ( letters, nextSeed ) =
                    Random.step (Random.list 4 letter) seed

                code =
                    String.fromList letters
            in
            if Dict.member code model.rooms then
                attempt nextSeed

            else
                code
    in
    attempt (Random.initialSeed (now + model.roomsMade * 7919))


forgetOldRooms : Int -> Dict String Room -> Dict String Room
forgetOldRooms now =
    Dict.filter (\_ room -> now - room.createdAt < 14 * 24 * 60 * 60 * 1000)
