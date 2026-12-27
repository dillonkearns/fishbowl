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


{-| A connected browser tab, keyed by client id. `screen` is for a TV or laptop
that everybody looks at, which nobody plays on.
-}
type alias Phone =
    { session : String, room : Maybe String, screen : Bool }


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

    -- Somebody wants the whole game on this phone, although a shared screen has
    -- it too. It lasts until the game is over.
    , showHere : Bool
    , drafts : Dict PlayerId (List String)
    , answerDrafts : Dict PlayerId String
    , promptDraft : String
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
    | PlayingMoments Moments


{-| The page at /moments: a room that exists only in this browser, with several
phones in it. `Moments.elm` has the script.
-}
type alias Moments =
    { moment : String

    -- How many steps of the script have happened.
    , beat : Int

    -- Only the options that aren't at their usual setting.
    , options : Dict String Int
    , room : Room
    , phones : List MomentPhone

    -- The time in the room, which stands still while it's frozen, and the
    -- browser's time when it last moved.
    , now : Int
    , heardAt : Maybe Int
    , beatAt : Int
    , autoplay : Bool
    , frozen : Bool

    -- Somebody has tapped a phone and done something else.
    , offScript : Bool

    -- The one phone to look at, if it isn't all of them.
    , only : Maybe String
    , window : { width : Int, height : Int }
    }


type alias MomentPhone =
    { session : String, label : String, width : Int, height : Int, model : FrontendModel }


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
    | PressedShowHere
    | PressedAddPerson
    | PressedCancelAdd
    | TypedWord PlayerId Int String
    | TypedPrompt String
    | TypedAnswer PlayerId String
    | PressedAnswer PlayerId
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
    | InMoments MomentsMsg


type MomentsMsg
    = MeasuredWindow Int Int
    | PressedNextBeat
    | PressedBeat Int
    | PressedAutoplay
    | PressedFreeze
      -- A slider that is still being dragged, and then let go of.
    | TurnedOption String Int
    | SettledOption
    | ChoseOption String Int
    | PressedOnly String
    | OnPhone String FrontendMsg


type ToBackend
    = CreateRoom
    | OpenRoom String
      -- The same, to be the screen that everybody looks at.
    | ShowRoom String
    | Do String Action


type BackendMsg
    = Connected SessionId ClientId
    | Disconnected SessionId ClientId
    | GotRequest SessionId ClientId ToBackend Effect.Time.Posix
    | SomebodyLeft String Effect.Time.Posix
    | CheckedClocks Effect.Time.Posix


type ToFrontend
    = Hello
    | RoomIs RoomView
    | NoSuchRoom String
