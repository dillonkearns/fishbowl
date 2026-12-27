module TeamTests exposing (suite)

{-| Whoever finishes their words early gets to decide something about the team:
the ride, the color or the name. The last one done never does, so nobody is
waiting for them.
-}

import Dict
import Expect
import Fuzz
import Game exposing (Action(..), Room)
import Rides
import RoomView
import Set
import TeamColor exposing (TeamColor(..))
import Test exposing (Test, describe, fuzz2, test)


host : String
host =
    "host-phone"


at : Int -> String -> Action -> Room -> Room
at now session =
    Game.apply { now = now, session = session, hostHere = True, here = [] }


{-| Everybody on the first team, each on a phone of their own: "p1", "p2" and
so on. One more, "other", is alone on the second team as player 9 or so.
-}
team : Int -> Room
team size =
    let
        empty =
            Game.newRoom { code = "ABCD", now = 1000, session = host } |> at 0 host (SetWordsPerPlayer 1)

        joinOne n room =
            room |> at 0 ("p" ++ String.fromInt n) (Join ("P" ++ String.fromInt n) n) |> at 0 host (MovePlayer n 0)
    in
    List.foldl joinOne empty (List.range 1 size)
        |> at 0 "other" (Join "Other" 15)
        |> at 0 host (MovePlayer (size + 1) 1)


done : Int -> Room -> Room
done id room =
    let
        session =
            Dict.get id room.players |> Maybe.map .session |> Maybe.withDefault ""
    in
    room |> at (1000 * id) session (SetWord id 0 "Karaoke") |> at (1000 * id) session (Finalize id)


jobs : Room -> List (Maybe Int)
jobs room =
    [ Game.captain 0 room, Game.painter 0 room, Game.namer 0 room ]


suite : Test
suite =
    describe "Teams"
        [ describe "Who decides what"
            [ test "is spread over the first three of four" <|
                \_ -> team 4 |> done 1 |> done 2 |> done 3 |> jobs |> Expect.equal [ Just 1, Just 2, Just 3 ]
            , test "is shared by the first two of three" <|
                \_ -> team 3 |> done 1 |> done 2 |> jobs |> Expect.equal [ Just 1, Just 2, Just 2 ]
            , test "is all up to the first of two" <|
                \_ -> team 2 |> done 1 |> jobs |> Expect.equal [ Just 1, Just 1, Just 1 ]
            , test "is all up to somebody on their own" <|
                \_ -> team 1 |> done 1 |> jobs |> Expect.equal [ Just 1, Just 1, Just 1 ]
            , test "is still open until enough of them are done" <|
                \_ -> team 4 |> done 1 |> jobs |> Expect.equal [ Just 1, Nothing, Nothing ]
            , test "moves along when the team shrinks" <|
                \_ -> team 3 |> done 1 |> at 9000 host (RemovePlayer 3) |> jobs |> Expect.equal [ Just 1, Just 1, Just 1 ]
            , fuzz2 (Fuzz.intRange 2 8) (Fuzz.intRange 0 8) "never waits for the last one" <|
                \size finished ->
                    let
                        room =
                            List.foldl done (team size) (List.range 1 (min size finished))
                    in
                    ( List.member (Just size) (jobs room), finished >= size - 1 && List.member Nothing (jobs room) )
                        |> Expect.equal ( False, False )
            ]
        , describe "The color"
            [ test "is different for each team from the start" <|
                \_ -> team 1 |> at 0 host (SetTeamCount 4) |> .colors |> Expect.equal [ Coral, Lagoon, Kelp, Moonlight ]
            , test "is up to whoever has that job" <|
                \_ -> team 3 |> done 1 |> done 2 |> at 3000 "p2" (PickColor 0 Flamingo) |> .colors |> Expect.equal [ Flamingo, Lagoon ]
            , test "is not up to anybody else, even the host" <|
                \_ ->
                    team 3
                        |> done 1
                        |> done 2
                        |> at 3000 "p1" (PickColor 0 Flamingo)
                        |> at 3000 host (PickColor 0 Flamingo)
                        |> at 3000 "other" (PickColor 0 Flamingo)
                        |> .colors
                        |> Expect.equal [ Coral, Lagoon ]
            , test "can't be the one another team has" <|
                \_ -> team 2 |> done 1 |> at 3000 "p1" (PickColor 0 Lagoon) |> .colors |> Expect.equal [ Coral, Lagoon ]
            , test "is settled once the game starts" <|
                \_ -> team 2 |> done 1 |> at 3000 host StartGame |> at 4000 "p1" (PickColor 0 Flamingo) |> .colors |> Expect.equal [ Coral, Lagoon ]
            , test "stays with the team for the next game" <|
                \_ ->
                    team 2
                        |> done 1
                        |> at 3000 "p1" (PickColor 0 Flamingo)
                        |> at 4000 host StartGame
                        |> at 5000 host PlayAgain
                        |> .colors
                        |> Expect.equal [ Flamingo, Lagoon ]
            , test "is a free one for a team added later" <|
                \_ ->
                    team 2
                        |> done 1
                        |> at 3000 "p1" (PickColor 0 Kelp)
                        |> at 4000 host (SetTeamCount 4)
                        |> (\room -> ( room.colors, room.teamNames ))
                        |> Expect.equal ( [ Kelp, Lagoon, Coral, Moonlight ], [ "Kelp", "Lagoon", "Coral", "Moonlight" ] )
            ]
        , describe "The name"
            [ test "follows the color until somebody names the team" <|
                \_ -> team 2 |> done 1 |> at 3000 "p1" (PickColor 0 Tangerine) |> .teamNames |> Expect.equal [ "Tangerine", "Lagoon" ]
            , test "stays when the color changes after that" <|
                \_ ->
                    team 2
                        |> done 1
                        |> at 3000 "p1" (RenameTeam 0 "Plan B")
                        |> at 3100 "p1" (PickColor 0 Tangerine)
                        |> .teamNames
                        |> Expect.equal [ "Plan B", "Lagoon" ]
            , test "has three ideas for every ride, short enough to use" <|
                \_ ->
                    List.map Rides.names Rides.all
                        |> List.map (\names -> ( List.length names, List.all (\name -> String.length name <= 20) names ))
                        |> Expect.equal (List.map (always ( 3, True )) Rides.all)
            ]
        , test "Every phone knows who decides what" <|
            \_ ->
                team 3
                    |> done 1
                    |> done 2
                    |> RoomView.forPhone { now = 0, session = "other", here = Set.empty, sharedScreen = False }
                    |> .fleet
                    |> List.map (\boat -> ( boat.captain, boat.painter, boat.namer ))
                    |> Expect.equal [ ( Just 1, Just 2, Just 2 ), ( Nothing, Nothing, Nothing ) ]
        ]
