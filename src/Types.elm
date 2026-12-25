module Types exposing (..)

import Browser exposing (UrlRequest)
import Dict exposing (Dict)
import Effect.Browser.Navigation
import Effect.Lamdera exposing (ClientId, SessionId)
import Effect.Time
import Game exposing (Action, PlayerId, Room, TeamId)
import Recap exposing (Recap)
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
    , muted : Bool

    -- New people waiting for their moment on the shared screen.
    , arrivals : List PlayerId
    , arrivalFrom : Int

    -- Creatures showing off at the edge of the screen during a game, and when
    -- each one popped up.
    , audience : List { player : PlayerId, from : Int }

    -- When this phone saw the game end, until it has counted
    -- up the scores and given everybody a title.
    , finaleFrom : Maybe Int

    -- When this phone saw a turn end, and the score before it.
    , recap : Maybe { from : Int, about : Recap }
    , renaming : Maybe { team : TeamId, name : String }

    -- Deep Down. The depth being chosen on this phone, until the server has it.
    -- `sent` is when the server last heard, by the browser's own clock.
    , aiming : Maybe { to : Int, held : Bool, sent : Float }

    -- Which way to point the flashlight. True is up.
    , way : Maybe Bool

    -- When this phone saw the dive or the search begin, until it is over.
    , diveFrom : Maybe Int
    , keepStill : Bool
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
    | PressedMute
    | PressedRenameTeam TeamId String
    | TypedTeamName String
    | PressedSaveTeamName
    | PressedHost
    | PickedHostTab HostTab
    | PressedPerson PlayerId
    | Asked Action
    | Did Action
    | ChangedMind
    | PressedSkipTitles
    | PressedSkipRecap
    | GrabbedDepth { to : Int, at : Float }
    | DraggedDepth { to : Int, at : Float }
    | LetGoOfDepth
    | NudgedDepth Int
    | PointedFlashlight Bool
    | KeepsStill Bool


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
