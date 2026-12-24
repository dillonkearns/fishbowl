module Types exposing (..)

import Browser exposing (UrlRequest)
import Dict exposing (Dict)
import Effect.Browser.Navigation
import Effect.Lamdera exposing (ClientId, SessionId)
import Effect.Time
import Game exposing (Action, PlayerId, Room)
import RoomView exposing (RoomView)
import Url exposing (Url)


type alias BackendModel =
    { rooms : Dict String Room
    , phones : Dict String Phone
    , roomsMade : Int
    }


{-| A connected browser tab, keyed by client id.
-}
type alias Phone =
    { session : String, room : Maybe String }


type alias FrontendModel =
    { key : Effect.Browser.Navigation.Key
    , origin : String
    , room : RoomStatus
    , now : Int
    , serverAhead : Int
    , nameDraft : String
    , creature : Int
    , codeDraft : String
    , adding : Bool
    , watching : Bool
    , drafts : Dict PlayerId (List String)
    , answerDrafts : Dict PlayerId String
    , promptDraft : String
    , openAnswer : Maybe Int
    , hostOpen : Bool
    , hostTab : HostTab
    , editing : Maybe PlayerId
    , confirming : Maybe Action
    , shared : Bool
    }


type RoomStatus
    = NoRoom
    | Opening String
    | Missing String
    | InRoom RoomView
    | MeetingRegulars { inBowl : Int, times : Int }


type HostTab
    = NowTab
    | PeopleTab
    | GameTab


type FrontendMsg
    = UrlClicked UrlRequest
    | UrlChanged Url
    | Started Effect.Time.Posix
    | Ticked Effect.Time.Posix
    | Received RoomView Effect.Time.Posix
    | PressedCreateRoom
    | TypedCode String
    | PressedOpenCode
    | TypedName String
    | PickedCreature Int
    | ShowedOff Int
    | PressedJoin
    | PressedWatch
    | PressedAddPerson
    | PressedCancelAdd
    | TypedWord PlayerId Int String
    | TypedPrompt String
    | TypedAnswer PlayerId String
    | PressedAnswer PlayerId
    | PressedAnswerCard Int
    | PressedShare String
    | PressedHost
    | PickedHostTab HostTab
    | PressedPerson PlayerId
    | Asked Action
    | Did Action
    | ChangedMind


type ToBackend
    = CreateRoom
    | OpenRoom String
    | Do String Action


type BackendMsg
    = Connected SessionId ClientId
    | Disconnected SessionId ClientId
    | GotRequest SessionId ClientId ToBackend Effect.Time.Posix
    | CheckedClocks Effect.Time.Posix


type ToFrontend
    = Hello
    | RoomIs RoomView
    | NoSuchRoom String
