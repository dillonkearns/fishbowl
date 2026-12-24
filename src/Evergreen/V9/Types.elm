module Evergreen.V9.Types exposing (..)

import Browser
import Dict
import Effect.Browser.Navigation
import Effect.Lamdera
import Effect.Time
import Evergreen.V9.Game
import Evergreen.V9.RoomView
import Url


type RoomStatus
    = NoRoom
    | Opening String
    | Missing String
    | InRoom Evergreen.V9.RoomView.RoomView
    | MeetingRegulars
        { inBowl : Int
        , times : Int
        }


type HostTab
    = NowTab
    | PeopleTab
    | GameTab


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
    , drafts : Dict.Dict Evergreen.V9.Game.PlayerId (List String)
    , answerDrafts : Dict.Dict Evergreen.V9.Game.PlayerId String
    , promptDraft : String
    , openAnswer : Maybe Int
    , hostOpen : Bool
    , hostTab : HostTab
    , editing : Maybe Evergreen.V9.Game.PlayerId
    , confirming : Maybe Evergreen.V9.Game.Action
    , shared : Bool
    , muted : Bool
    , arrivals : List Evergreen.V9.Game.PlayerId
    , arrivalFrom : Int
    , audience :
        List
            { player : Evergreen.V9.Game.PlayerId
            , from : Int
            }
    , finaleFrom : Maybe Int
    , renaming :
        Maybe
            { team : Evergreen.V9.Game.TeamId
            , name : String
            }
    }


type alias Phone =
    { session : String
    , room : Maybe String
    }


type alias BackendModel =
    { rooms : Dict.Dict String Evergreen.V9.Game.Room
    , phones : Dict.Dict String Phone
    , roomsMade : Int
    }


type FrontendMsg
    = UrlClicked Browser.UrlRequest
    | UrlChanged Url.Url
    | Started Effect.Time.Posix
    | Ticked Effect.Time.Posix
    | Received Evergreen.V9.RoomView.RoomView Effect.Time.Posix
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
    | TypedWord Evergreen.V9.Game.PlayerId Int String
    | TypedPrompt String
    | TypedAnswer Evergreen.V9.Game.PlayerId String
    | PressedAnswer Evergreen.V9.Game.PlayerId
    | PressedAnswerCard Int
    | PressedShare String
    | PressedMute
    | PressedRenameTeam Evergreen.V9.Game.TeamId String
    | TypedTeamName String
    | PressedSaveTeamName
    | PressedHost
    | PickedHostTab HostTab
    | PressedPerson Evergreen.V9.Game.PlayerId
    | Asked Evergreen.V9.Game.Action
    | Did Evergreen.V9.Game.Action
    | ChangedMind
    | PressedSkipTitles


type ToBackend
    = CreateRoom
    | OpenRoom String
    | Do String Evergreen.V9.Game.Action


type BackendMsg
    = Connected Effect.Lamdera.SessionId Effect.Lamdera.ClientId
    | Disconnected Effect.Lamdera.SessionId Effect.Lamdera.ClientId
    | GotRequest Effect.Lamdera.SessionId Effect.Lamdera.ClientId ToBackend Effect.Time.Posix
    | CheckedClocks Effect.Time.Posix


type ToFrontend
    = Hello
    | RoomIs Evergreen.V9.RoomView.RoomView
    | NoSuchRoom String
