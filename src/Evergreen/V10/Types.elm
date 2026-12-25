module Evergreen.V10.Types exposing (..)

import Browser
import Dict
import Effect.Browser.Navigation
import Effect.Lamdera
import Effect.Time
import Evergreen.V10.Game
import Evergreen.V10.RoomView
import Url


type RoomStatus
    = NoRoom
    | Opening String
    | Missing String
    | InRoom Evergreen.V10.RoomView.RoomView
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
    , drafts : Dict.Dict Evergreen.V10.Game.PlayerId (List String)
    , answerDrafts : Dict.Dict Evergreen.V10.Game.PlayerId String
    , promptDraft : String
    , openAnswer : Maybe Int
    , hostOpen : Bool
    , hostTab : HostTab
    , editing : Maybe Evergreen.V10.Game.PlayerId
    , confirming : Maybe Evergreen.V10.Game.Action
    , shared : Bool
    , muted : Bool
    , arrivals : List Evergreen.V10.Game.PlayerId
    , arrivalFrom : Int
    , audience :
        List
            { player : Evergreen.V10.Game.PlayerId
            , from : Int
            }
    , finaleFrom : Maybe Int
    , renaming :
        Maybe
            { team : Evergreen.V10.Game.TeamId
            , name : String
            }
    , aiming :
        Maybe
            { to : Int
            , held : Bool
            , sent : Float
            }
    , way : Maybe Bool
    , diveFrom : Maybe Int
    , keepStill : Bool
    }


type alias Phone =
    { session : String
    , room : Maybe String
    }


type alias BackendModel =
    { rooms : Dict.Dict String Evergreen.V10.Game.Room
    , phones : Dict.Dict String Phone
    , roomsMade : Int
    }


type FrontendMsg
    = UrlClicked Browser.UrlRequest
    | UrlChanged Url.Url
    | Started Effect.Time.Posix
    | Ticked Effect.Time.Posix
    | Received Evergreen.V10.RoomView.RoomView Effect.Time.Posix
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
    | TypedWord Evergreen.V10.Game.PlayerId Int String
    | TypedPrompt String
    | TypedAnswer Evergreen.V10.Game.PlayerId String
    | PressedAnswer Evergreen.V10.Game.PlayerId
    | PressedAnswerCard Int
    | PressedShare String
    | PressedMute
    | PressedRenameTeam Evergreen.V10.Game.TeamId String
    | TypedTeamName String
    | PressedSaveTeamName
    | PressedHost
    | PickedHostTab HostTab
    | PressedPerson Evergreen.V10.Game.PlayerId
    | Asked Evergreen.V10.Game.Action
    | Did Evergreen.V10.Game.Action
    | ChangedMind
    | PressedSkipTitles
    | GrabbedDepth
        { to : Int
        , at : Float
        }
    | DraggedDepth
        { to : Int
        , at : Float
        }
    | LetGoOfDepth
    | NudgedDepth Int
    | PointedFlashlight Bool
    | KeepsStill Bool


type ToBackend
    = CreateRoom
    | OpenRoom String
    | Do String Evergreen.V10.Game.Action


type BackendMsg
    = Connected Effect.Lamdera.SessionId Effect.Lamdera.ClientId
    | Disconnected Effect.Lamdera.SessionId Effect.Lamdera.ClientId
    | GotRequest Effect.Lamdera.SessionId Effect.Lamdera.ClientId ToBackend Effect.Time.Posix
    | CheckedClocks Effect.Time.Posix


type ToFrontend
    = Hello
    | RoomIs Evergreen.V10.RoomView.RoomView
    | NoSuchRoom String
