module Evergreen.V13.Types exposing (..)

import Browser
import Dict
import Effect.Browser.Navigation
import Effect.Lamdera
import Effect.Time
import Evergreen.V13.Game
import Evergreen.V13.Recap
import Evergreen.V13.RoomView
import Url


type RoomStatus
    = NoRoom
    | Opening String
    | Missing String
    | InRoom Evergreen.V13.RoomView.RoomView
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
    , drafts : Dict.Dict Evergreen.V13.Game.PlayerId (List String)
    , answerDrafts : Dict.Dict Evergreen.V13.Game.PlayerId String
    , promptDraft : String
    , openAnswer : Maybe Int
    , hostOpen : Bool
    , hostTab : HostTab
    , editing : Maybe Evergreen.V13.Game.PlayerId
    , confirming : Maybe Evergreen.V13.Game.Action
    , shared : Bool
    , muted : Bool
    , arrivals : List Evergreen.V13.Game.PlayerId
    , arrivalFrom : Int
    , audience :
        List
            { player : Evergreen.V13.Game.PlayerId
            , from : Int
            }
    , finaleFrom : Maybe Int
    , recap :
        Maybe
            { from : Int
            , about : Evergreen.V13.Recap.Recap
            }
    , renaming :
        Maybe
            { team : Evergreen.V13.Game.TeamId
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
    { rooms : Dict.Dict String Evergreen.V13.Game.Room
    , phones : Dict.Dict String Phone
    , roomsMade : Int
    }


type FrontendMsg
    = UrlClicked Browser.UrlRequest
    | UrlChanged Url.Url
    | Started Effect.Time.Posix
    | Ticked Effect.Time.Posix
    | Received Evergreen.V13.RoomView.RoomView Effect.Time.Posix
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
    | TypedWord Evergreen.V13.Game.PlayerId Int String
    | TypedPrompt String
    | TypedAnswer Evergreen.V13.Game.PlayerId String
    | PressedAnswer Evergreen.V13.Game.PlayerId
    | PressedAnswerCard Int
    | PressedShare String
    | PressedMute
    | PressedRenameTeam Evergreen.V13.Game.TeamId String
    | TypedTeamName String
    | PressedSaveTeamName
    | PressedHost
    | PickedHostTab HostTab
    | PressedPerson Evergreen.V13.Game.PlayerId
    | Asked Evergreen.V13.Game.Action
    | Did Evergreen.V13.Game.Action
    | ChangedMind
    | PressedSkipTitles
    | PressedSkipRecap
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
    | Do String Evergreen.V13.Game.Action


type BackendMsg
    = Connected Effect.Lamdera.SessionId Effect.Lamdera.ClientId
    | Disconnected Effect.Lamdera.SessionId Effect.Lamdera.ClientId
    | GotRequest Effect.Lamdera.SessionId Effect.Lamdera.ClientId ToBackend Effect.Time.Posix
    | CheckedClocks Effect.Time.Posix


type ToFrontend
    = Hello
    | RoomIs Evergreen.V13.RoomView.RoomView
    | NoSuchRoom String
