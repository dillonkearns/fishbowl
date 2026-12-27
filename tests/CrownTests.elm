module CrownTests exposing (suite)

{-| The crown that goes to whoever last won a game of Things.
-}

import Dict
import Expect
import Game exposing (Action(..), Mode(..), Phase(..), Room)
import Hats exposing (Hat(..))
import RoomView exposing (RoomView)
import Set
import Test exposing (Test, describe, test)
import Things


host : String
host =
    "host-phone"


at : Action -> Room -> Room
at action =
    Game.apply { now = 0, session = host, hostHere = True, here = [] } action


{-| Dillon 1 is the pufferfish in a bowler, Maya 2 the octopus in a beret and
Sam 3 the crab, who has no hat.
-}
lobby : Room
lobby =
    Game.newRoom { code = "ABCD", now = 1000, session = host }
        |> at (Join "Dillon" 1)
        |> at (Join "Maya" 2)
        |> at (Join "Sam" 9)
        |> at (ChooseMode Things)


{-| Play a game that ends with these points.
-}
ending : List ( Int, Int ) -> Room -> Room
ending points room =
    let
        started =
            at PlayAgain room |> at StartGame
    in
    case started.phase of
        PlayingThings game ->
            let
                state =
                    game.state
            in
            { started | phase = PlayingThings { game | state = { state | points = Dict.fromList points, stage = Things.Over } } }

        _ ->
            started


see : Room -> RoomView
see =
    RoomView.forPhone { now = 0, session = host, here = Set.singleton host, sharedScreen = False }


hats : RoomView -> List (Maybe Hat)
hats =
    .people >> List.map .hat


news : Room -> Maybe String
news =
    see >> .crowning >> Maybe.map .line


suite : Test
suite =
    describe "The crown"
        [ test "nobody has it before a game is won" <|
            \_ -> hats (see lobby) |> Expect.equal [ Just Bowler, Just Beret, Nothing ]
        , test "the winner wears it in the next lobby" <|
            \_ -> lobby |> ending [ ( 2, 3 ), ( 1, 1 ) ] |> at BackToLobby |> see |> hats |> Expect.equal [ Just Bowler, Just Crown, Nothing ]
        , test "and all through the next game" <|
            \_ -> lobby |> ending [ ( 2, 3 ) ] |> at PlayAgain |> see |> hats |> Expect.equal [ Just Bowler, Just Crown, Nothing ]
        , test "the count doesn't give away who is getting it" <|
            \_ ->
                lobby
                    |> ending [ ( 2, 3 ) ]
                    |> ending [ ( 1, 3 ) ]
                    |> see
                    |> Expect.all
                        [ hats >> Expect.equal [ Just Bowler, Just Crown, Nothing ]
                        , RoomView.crowned >> hats >> Expect.equal [ Just Crown, Just Beret, Nothing ]
                        ]
        , test "the first one is won, and after that it's taken from somebody" <|
            \_ ->
                lobby
                    |> ending [ ( 2, 3 ) ]
                    |> Expect.all
                        [ news >> Expect.equal (Just "Maya wins the crown")
                        , ending [ ( 1, 3 ) ] >> news >> Expect.equal (Just "Dillon takes the crown from Maya")
                        ]
        , test "winning again keeps it, and counts" <|
            \_ ->
                lobby
                    |> ending [ ( 2, 3 ) ]
                    |> ending [ ( 2, 3 ) ]
                    |> Expect.all
                        [ news >> Expect.equal (Just "Maya keeps the crown, 2 in a row")
                        , ending [ ( 2, 3 ) ] >> news >> Expect.equal (Just "Maya keeps the crown, 3 in a row")
                        , ending [ ( 1, 3 ) ] >> ending [ ( 2, 3 ) ] >> ending [ ( 2, 3 ) ] >> news >> Expect.equal (Just "Maya keeps the crown, 2 in a row")
                        ]
        , test "a tie isn't enough to take it, whether or not the champ is in it" <|
            \_ ->
                lobby
                    |> ending [ ( 2, 3 ) ]
                    |> Expect.all
                        [ ending [ ( 1, 3 ), ( 3, 3 ) ] >> news >> Expect.equal (Just "A tie, so Maya keeps the crown")
                        , ending [ ( 1, 3 ), ( 2, 3 ) ] >> news >> Expect.equal (Just "A tie, so Maya keeps the crown")
                        , ending [ ( 1, 3 ), ( 3, 3 ) ] >> at BackToLobby >> see >> hats >> Expect.equal [ Just Bowler, Just Crown, Nothing ]
                        ]
        , test "a tie for the very first one leaves it for the next game" <|
            \_ ->
                lobby
                    |> ending [ ( 1, 3 ), ( 3, 3 ) ]
                    |> Expect.all
                        [ news >> Expect.equal Nothing
                        , at BackToLobby >> see >> hats >> Expect.equal [ Just Bowler, Just Beret, Nothing ]
                        ]
        , test "a game nobody scored in changes nothing" <|
            \_ ->
                lobby
                    |> ending [ ( 2, 3 ) ]
                    |> ending []
                    |> Expect.all
                        [ news >> Expect.equal Nothing
                        , at BackToLobby >> see >> hats >> Expect.equal [ Just Bowler, Just Crown, Nothing ]
                        ]
        , test "stopping halfway changes nothing" <|
            \_ -> lobby |> ending [ ( 2, 3 ) ] |> at PlayAgain |> at BackToLobby |> see |> hats |> Expect.equal [ Just Bowler, Just Crown, Nothing ]
        , test "if the champ has left, the next winner just wins it" <|
            \_ -> lobby |> ending [ ( 2, 3 ) ] |> at BackToLobby |> at (RemovePlayer 2) |> at (Join "Jo" 12) |> ending [ ( 1, 3 ) ] |> news |> Expect.equal (Just "Dillon wins the crown")
        , test "in Fishbowl everybody is back in their own hats, and it's still there after" <|
            \_ ->
                lobby
                    |> ending [ ( 2, 3 ) ]
                    |> at BackToLobby
                    |> at (ChooseMode Fishbowl)
                    |> Expect.all
                        [ see >> hats >> Expect.equal [ Just Bowler, Just Beret, Nothing ]
                        , at (ChooseMode Things) >> see >> hats >> Expect.equal [ Just Bowler, Just Crown, Nothing ]
                        ]
        , test "a bare head in Fishbowl never gets the crown out of the bowl" <|
            \_ -> List.member Crown Hats.all |> Expect.equal False
        ]
