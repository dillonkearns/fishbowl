module Evergreen.V16.Types exposing (..)

import Browser
import Dict
import Effect.Browser.Navigation
import Effect.Lamdera
import Effect.Time
import Evergreen.V16.Game
import Evergreen.V16.Recap
import Evergreen.V16.RoomView
import Url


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
    , showHere : Bool
    , drafts : Dict.Dict Evergreen.V16.Game.PlayerId (List String)
    , answerDrafts : Dict.Dict Evergreen.V16.Game.PlayerId String
    , promptDraft : String
    , hostOpen : Bool
    , hostTab : HostTab
    , editing : Maybe Evergreen.V16.Game.PlayerId
    , confirming : Maybe Evergreen.V16.Game.Action
    , shared : Bool
    , muted : Bool
    , arrivals : List Evergreen.V16.Game.PlayerId
    , arrivalFrom : Int
    , audience :
        List
            { player : Evergreen.V16.Game.PlayerId
            , from : Int
            }
    , finaleFrom : Maybe Int
    , recap :
        Maybe
            { from : Int
            , about : Evergreen.V16.Recap.Recap
            }
    , renaming :
        Maybe
            { team : Evergreen.V16.Game.TeamId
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


type alias MomentPhone =
    { session : String
    , label : String
    , width : Int
    , height : Int
    , model : FrontendModel
    }


type alias Moments =
    { moment : String
    , beat : Int
    , options : Dict.Dict String Int
    , room : Evergreen.V16.Game.Room
    , phones : List MomentPhone
    , now : Int
    , heardAt : Maybe Int
    , beatAt : Int
    , autoplay : Bool
    , frozen : Bool
    , offScript : Bool
    , only : Maybe String
    , window :
        { width : Int
        , height : Int
        }
    }


type RoomStatus
    = NoRoom
    | Opening String
    | Missing String
    | InRoom Evergreen.V16.RoomView.RoomView
    | MeetingRegulars
        { inBowl : Int
        , times : Int
        }
    | PlayingMoments Moments


type alias Phone =
    { session : String
    , room : Maybe String
    , screen : Bool
    }


type alias BackendModel =
    { rooms : Dict.Dict String Evergreen.V16.Game.Room
    , phones : Dict.Dict String Phone
    , roomsMade : Int
    }


type MomentsMsg
    = MeasuredWindow Int Int
    | PressedNextBeat
    | PressedBeat Int
    | PressedAutoplay
    | PressedFreeze
    | TurnedOption String Int
    | SettledOption
    | ChoseOption String Int
    | PressedOnly String
    | OnPhone String FrontendMsg


type FrontendMsg
    = UrlClicked Browser.UrlRequest
    | UrlChanged Url.Url
    | Started Effect.Time.Posix
    | Ticked Effect.Time.Posix
    | Received Evergreen.V16.RoomView.RoomView Effect.Time.Posix
    | PressedCreateRoom
    | TypedCode String
    | PressedOpenCode
    | TypedName String
    | PickedCreature Int
    | ShowedOff Int
    | PressedJoin
    | PressedWatch
    | PressedShowHere
    | PressedAddPerson
    | PressedCancelAdd
    | TypedWord Evergreen.V16.Game.PlayerId Int String
    | TypedPrompt String
    | TypedAnswer Evergreen.V16.Game.PlayerId String
    | PressedAnswer Evergreen.V16.Game.PlayerId
    | PressedShare String
    | PressedMute
    | PressedRenameTeam Evergreen.V16.Game.TeamId String
    | TypedTeamName String
    | PressedSaveTeamName
    | PressedHost
    | PickedHostTab HostTab
    | PressedPerson Evergreen.V16.Game.PlayerId
    | Asked Evergreen.V16.Game.Action
    | Did Evergreen.V16.Game.Action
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
    | InMoments MomentsMsg


type ToBackend
    = CreateRoom
    | OpenRoom String
    | ShowRoom String
    | Do String Evergreen.V16.Game.Action


type BackendMsg
    = Connected Effect.Lamdera.SessionId Effect.Lamdera.ClientId
    | Disconnected Effect.Lamdera.SessionId Effect.Lamdera.ClientId
    | GotRequest Effect.Lamdera.SessionId Effect.Lamdera.ClientId ToBackend Effect.Time.Posix
    | SomebodyLeft String Effect.Time.Posix
    | CheckedClocks Effect.Time.Posix


type ToFrontend
    = Hello
    | RoomIs Evergreen.V16.RoomView.RoomView
    | NoSuchRoom String
