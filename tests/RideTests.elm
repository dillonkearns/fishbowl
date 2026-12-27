module RideTests exposing (suite)

{-| The first one on a team to finish is its captain and picks what everybody
rides in. The score is then a race between the rides.
-}

import Dict
import Expect
import Fuzz
import Game exposing (Action(..), Mode(..), Phase(..), Room)
import Race
import Rides exposing (Ride(..))
import RoomView
import Set
import Test exposing (Test, describe, fuzz2, test)


host : String
host =
    "host-phone"


at : Int -> String -> Action -> Room -> Room
at now session =
    Game.apply { now = now, session = session, hostHere = True, here = [] }


{-| Coral has Dillon 1 and Sam 3, Lagoon has Maya 2 and Jo 4.
-}
lobby : Room
lobby =
    Game.newRoom { code = "ABCD", now = 1000, session = host }
        |> at 0 host (Join "Dillon" 1)
        |> at 0 "maya" (Join "Maya" 2)
        |> at 0 "sam" (Join "Sam" 9)
        |> at 0 "jo" (Join "Jo" 12)
        |> at 0 host (SetWordsPerPlayer 1)


finishes : Int -> String -> Int -> Room -> Room
finishes now session id room =
    room |> at now session (SetWord id 0 "Karaoke") |> at now session (Finalize id)


captains : Room -> List (Maybe Int)
captains room =
    List.indexedMap (\team _ -> Game.captain team room) room.teamNames


rideOf : Int -> Room -> Maybe Ride
rideOf team room =
    Dict.get team room.rides


gotIt : Int -> Room -> Room
gotIt now room =
    case room.phase of
        Playing game ->
            case game.bowl of
                word :: _ ->
                    at now host (Guessed word) room

                [] ->
                    room

        _ ->
            room


allDifferent : List Ride -> Bool
allDifferent rides =
    List.all (\ride -> List.length (List.filter ((==) ride) rides) == 1) rides


suite : Test
suite =
    describe "Rides"
        [ describe "The captain"
            [ test "is nobody until somebody finishes" <|
                \_ -> ( captains lobby, Dict.toList lobby.rides ) |> Expect.equal ( [ Nothing, Nothing ], [] )
            , test "is the first on each team to finish" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> finishes 2000 host 1
                        |> finishes 3000 "maya" 2
                        |> captains
                        |> Expect.equal [ Just 3, Just 2 ]
            , test "takes words, not just pressing the button" <|
                \_ -> lobby |> at 1000 "sam" (Finalize 3) |> captains |> Expect.equal [ Nothing, Nothing ]
            , test "can go back and change a word without losing the job" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> at 1500 "sam" (Unfinalize 3)
                        |> finishes 2000 host 1
                        |> finishes 3000 "sam" 3
                        |> captains
                        |> Expect.equal [ Just 3, Nothing ]
            , test "hands over to the next one done when they leave" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> finishes 2000 host 1
                        |> at 3000 host (RemovePlayer 3)
                        |> captains
                        |> Expect.equal [ Just 1, Nothing ]
            , test "is anybody's again when everyone writes new words" <|
                \_ ->
                    let
                        again =
                            lobby |> finishes 1000 "sam" 3 |> at 2000 host StartGame |> at 3000 host PlayAgain
                    in
                    ( captains again, Dict.toList again.rides ) |> Expect.equal ( [ Nothing, Nothing ], [] )
            ]
        , test "Each new game is a new race to be captain, and for the same rides" <|
            \_ ->
                let
                    second =
                        lobby
                            |> finishes 1000 "sam" 3
                            |> at 1100 "sam" (PickRide 0 Couch)
                            |> finishes 1200 "maya" 2
                            |> at 2000 host StartGame
                            |> at 3000 host PlayAgain
                            |> finishes 4000 "jo" 4
                            |> at 4100 "jo" (PickRide 1 Couch)
                            |> finishes 4200 host 1
                            |> at 4300 host (PickRide 0 Couch)
                in
                ( captains second, rideOf 1 second, rideOf 0 second == Just Couch )
                    |> Expect.equal ( [ Just 1, Just 4 ], Just Couch, False )
        , describe "The ride"
            [ test "turns up with the captain, so nobody is stuck without one" <|
                \_ ->
                    let
                        room =
                            lobby |> finishes 1000 "sam" 3
                    in
                    ( rideOf 0 room /= Nothing, rideOf 1 room ) |> Expect.equal ( True, Nothing )
            , test "is the captain's to pick, as often as they like" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> at 2000 "sam" (PickRide 0 Bathtub)
                        |> at 2100 "sam" (PickRide 0 Couch)
                        |> rideOf 0
                        |> Expect.equal (Just Couch)
            , test "is nobody else's, even the host's" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> finishes 1100 host 1
                        |> at 2000 "sam" (PickRide 0 Couch)
                        |> at 2100 host (PickRide 0 Bathtub)
                        |> at 2200 "maya" (PickRide 0 Bathtub)
                        |> rideOf 0
                        |> Expect.equal (Just Couch)
            , test "can't be the one another team has" <|
                \_ ->
                    let
                        room =
                            lobby
                                |> finishes 1000 "sam" 3
                                |> at 2000 "sam" (PickRide 0 Couch)
                                |> finishes 3000 "maya" 2
                                |> at 4000 "maya" (PickRide 1 Couch)
                    in
                    ( rideOf 0 room, rideOf 1 room == Just Couch, rideOf 1 room == Nothing )
                        |> Expect.equal ( Just Couch, False, False )
            , test "is settled once the game starts" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> at 2000 "sam" (PickRide 0 Couch)
                        |> at 3000 host StartGame
                        |> at 4000 "sam" (PickRide 0 Canoe)
                        |> rideOf 0
                        |> Expect.equal (Just Couch)
            , test "stays when going back to the lobby with the same words" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> at 2000 "sam" (PickRide 0 Couch)
                        |> at 3000 host StartGame
                        |> at 4000 host BackToLobby
                        |> rideOf 0
                        |> Expect.equal (Just Couch)
            , test "is given to every team when the game starts, all different" <|
                \_ ->
                    let
                        rides =
                            lobby
                                |> at 500 host (SetTeamCount 4)
                                |> finishes 1000 "sam" 3
                                |> at 3000 host StartGame
                                |> .rides
                                |> Dict.values
                    in
                    ( List.length rides, allDifferent rides ) |> Expect.equal ( 4, True )
            , test "is given to a team added in the middle of a game, too" <|
                \_ ->
                    let
                        rides =
                            lobby
                                |> finishes 1000 "sam" 3
                                |> at 3000 host StartGame
                                |> at 4000 host (SetTeamCount 4)
                                |> .rides
                    in
                    ( Dict.keys rides, allDifferent (Dict.values rides) ) |> Expect.equal ( [ 0, 1, 2, 3 ], True )
            , test "is free again when its team is gone" <|
                \_ ->
                    lobby
                        |> at 500 host (SetTeamCount 3)
                        |> at 600 host (MovePlayer 4 2)
                        |> finishes 1000 "jo" 4
                        |> at 2000 host (SetTeamCount 2)
                        |> .rides
                        |> Dict.get 2
                        |> Expect.equal Nothing
            , test "shows on every phone, with its captain" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> at 2000 "sam" (PickRide 0 Couch)
                        |> RoomView.forPhone { now = 0, session = "maya", here = Set.empty, sharedScreen = False }
                        |> .fleet
                        |> List.map (\boat -> ( boat.team, boat.captain, boat.ride ))
                        |> Expect.equal [ ( 0, Just 3, Just Couch ), ( 1, Nothing, Nothing ) ]
            ]
        , describe "The race"
            [ test "only says nobody has moved while that's true" <|
                \_ ->
                    ( Race.quietLine [ 0, 0 ], Race.quietLine [ 9, 1 ] )
                        |> Expect.equal ( Just "Nobody's moved yet", Nothing )
            , test "shows what was just won when the bowl is emptied in the middle of a turn" <|
                \_ ->
                    lobby
                        |> finishes 1000 "sam" 3
                        |> finishes 1100 "maya" 2
                        |> at 2000 host StartGame
                        |> at 3000 host ClaimClues
                        |> at 4000 host StartClock
                        |> gotIt 5000
                        |> gotIt 6000
                        |> RoomView.forPhone { now = 6000, session = "maya", here = Set.empty, sharedScreen = False }
                        |> .game
                        |> Maybe.map (.scores >> List.map .gained)
                        |> Expect.equal (Just [ 2, 0 ])
            , test "starts at the start, even with points taken away" <|
                \_ -> List.map (Race.along { points = 36, teams = 2 }) [ 0, -2 ] |> Expect.equal [ 0, 0 ]
            , test "has the finish line at a fair share of the points" <|
                \_ -> Race.along { points = 36, teams = 2 } 18 |> Expect.within (Expect.Absolute 0.0001) Race.finish
            , test "copes with a game with no words" <|
                \_ -> Race.along { points = 0, teams = 2 } 0 |> Expect.equal 0
            , fuzz2 (Fuzz.intRange 0 90) (Fuzz.intRange 2 4) "always puts more points further along, and never off the end" <|
                \score teams ->
                    let
                        here =
                            Race.along { points = 90, teams = teams }
                    in
                    Expect.equal ( True, True ) ( here (score + 1) > here score, here (score + 1) <= 1 )
            , fuzz2 (Fuzz.intRange 0 45) (Fuzz.intRange 0 45) "always gets a winner over the line" <|
                \one two ->
                    let
                        three =
                            90 - one - two
                    in
                    List.map (Race.along { points = 90, teams = 3 }) [ one, two, three ]
                        |> List.maximum
                        |> Maybe.withDefault 0
                        |> Expect.atLeast (Race.finish - 0.0001)
            ]
        ]
