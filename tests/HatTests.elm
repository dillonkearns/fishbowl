module HatTests exposing (suite)

{-| Stealing hats in the lobby: a treat for finishing your words, and a nudge
for anybody who hasn't.
-}

import Dict
import Expect
import Game exposing (Action(..), Mode(..), Room)
import Hats exposing (Hat(..))
import RoomView exposing (RoomView)
import Set
import Sounds exposing (Sound(..))
import Test exposing (Test, describe, test)


host : String
host =
    "host-phone"


at : Int -> String -> Action -> Room -> Room
at now session =
    Game.apply { now = now, session = session, hostHere = True, here = [] }


{-| Dillon 1 is the pufferfish in a bowler, Maya 2 the octopus in a beret, Sam 3
the crab, who has no hat, and Jo 4 the otter in a captain's cap.
-}
lobby : Room
lobby =
    Game.newRoom { code = "ABCD", now = 1000, session = host }
        |> at 0 host (Join "Dillon" 1)
        |> at 0 "maya" (Join "Maya" 2)
        |> at 0 "sam" (Join "Sam" 9)
        |> at 0 "jo" (Join "Jo" 12)
        |> at 0 host (SetWordsPerPlayer 1)


finishes : String -> Int -> Room -> Room
finishes session id room =
    room |> at 10000 session (SetWord id 0 "Karaoke") |> at 10000 session (Finalize id)


hats : Room -> List (Maybe Hat)
hats room =
    Dict.values room.players |> List.map .hat


hatOf : Int -> Room -> Maybe Hat
hatOf id room =
    Dict.get id room.players |> Maybe.andThen .hat


see : String -> Room -> RoomView
see session =
    RoomView.forPhone { now = 0, session = session, here = Set.fromList [ host, "maya", "sam", "jo" ], sharedScreen = False }


asTheyCame : List (Maybe Hat)
asTheyCame =
    [ Just Bowler, Just Beret, Nothing, Just CaptainsCap ]


suite : Test
suite =
    describe "Hats"
        [ test "people arrive in their creature's own hat, if it has one" <|
            \_ -> hats lobby |> Expect.equal asTheyCame
        , test "changing creature before any stealing changes the hat too" <|
            \_ -> lobby |> at 0 "maya" (SetEmblem 2 4) |> hatOf 2 |> Expect.equal (Just Stetson)
        , test "the pirate turns up in a pirate hat, and somebody else can steal it" <|
            \_ ->
                let
                    room =
                        lobby |> at 0 "jo" (SetEmblem 4 19)
                in
                ( hatOf 4 room, room |> finishes "maya" 2 |> at 20000 "maya" (StealHat 2 4) |> hatOf 2 )
                    |> Expect.equal ( Just PirateHat, Just PirateHat )
        , test "but a stolen hat stays on" <|
            \_ ->
                lobby
                    |> finishes "maya" 2
                    |> at 20000 "maya" (StealHat 2 4)
                    |> at 21000 "maya" (SetEmblem 2 4)
                    |> hatOf 2
                    |> Expect.equal (Just CaptainsCap)
        , describe "Finishing your words"
            [ test "a bare head gets a hat nobody else is wearing" <|
                \_ ->
                    case lobby |> finishes "sam" 3 |> hatOf 3 of
                        Just hat ->
                            List.member (Just hat) asTheyCame |> Expect.equal False

                        Nothing ->
                            Expect.fail "Sam is still bareheaded"
            , test "a hat you already have stays put" <|
                \_ -> lobby |> finishes "maya" 2 |> hats |> Expect.equal asTheyCame
            , test "pressing it with words missing gets you nothing" <|
                \_ -> lobby |> at 0 "sam" (Finalize 3) |> hatOf 3 |> Expect.equal Nothing
            ]
        , describe "Stealing"
            [ test "swaps the two hats, even with somebody still writing" <|
                \_ ->
                    lobby
                        |> finishes "maya" 2
                        |> at 20000 "maya" (StealHat 2 4)
                        |> hats
                        |> Expect.equal [ Just Bowler, Just CaptainsCap, Nothing, Just Beret ]
            , test "isn't allowed until your own words are in" <|
                \_ -> lobby |> at 20000 "maya" (StealHat 2 4) |> hats |> Expect.equal asTheyCame
            , test "stops again if you take your words back out" <|
                \_ -> lobby |> finishes "maya" 2 |> at 11000 "maya" (Unfinalize 2) |> at 20000 "maya" (StealHat 2 4) |> hats |> Expect.equal asTheyCame
            , test "can't be done with somebody else's creature, even by the host" <|
                \_ -> lobby |> finishes "maya" 2 |> at 20000 host (StealHat 2 4) |> hats |> Expect.equal asTheyCame
            , test "needs a hat to steal, and it can't be your own" <|
                \_ ->
                    lobby
                        |> finishes "maya" 2
                        |> at 20000 "maya" (StealHat 2 3)
                        |> at 20000 "maya" (StealHat 2 2)
                        |> hats
                        |> Expect.equal asTheyCame
            , test "takes a rest before the next one" <|
                \_ ->
                    lobby
                        |> finishes "maya" 2
                        |> at 20000 "maya" (StealHat 2 4)
                        |> at (20000 + Game.stealRestMs - 1) "maya" (StealHat 2 1)
                        |> hatOf 1
                        |> Expect.equal (Just Bowler)
            , test "and then you can go again" <|
                \_ ->
                    lobby
                        |> finishes "maya" 2
                        |> at 20000 "maya" (StealHat 2 4)
                        |> at (20000 + Game.stealRestMs) "maya" (StealHat 2 1)
                        |> hatOf 2
                        |> Expect.equal (Just Bowler)
            , test "being robbed doesn't make you wait to steal it back" <|
                \_ ->
                    lobby
                        |> finishes "maya" 2
                        |> finishes "jo" 4
                        |> at 20000 "maya" (StealHat 2 4)
                        |> at 20500 "jo" (StealHat 4 2)
                        |> hats
                        |> Expect.equal asTheyCame
            , test "stops when the game starts, and the hats stay on through it and after" <|
                \_ ->
                    let
                        playing =
                            lobby |> finishes "maya" 2 |> at 20000 "maya" (StealHat 2 4) |> at 21000 host StartGame
                    in
                    ( playing |> at 40000 "maya" (StealHat 2 1) |> hatOf 2
                    , playing |> at 40000 host PlayAgain |> hatOf 2
                    )
                        |> Expect.equal ( Just CaptainsCap, Just CaptainsCap )
            , test "isn't part of the Things lobby" <|
                \_ -> lobby |> finishes "maya" 2 |> at 11000 host (ChooseMode Things) |> at 20000 "maya" (StealHat 2 4) |> hats |> Expect.equal asTheyCame
            ]
        , describe "What people see"
            [ test "every phone hears who took what" <|
                \_ ->
                    lobby
                        |> finishes "maya" 2
                        |> at 20000 "maya" (StealHat 2 4)
                        |> see "sam"
                        |> .theft
                        |> Expect.equal (Just { thief = 2, victim = 4, hat = CaptainsCap })
            , test "old news is gone once a game has started" <|
                \_ ->
                    lobby
                        |> finishes "maya" 2
                        |> at 20000 "maya" (StealHat 2 4)
                        |> at 21000 host StartGame
                        |> at 22000 host BackToLobby
                        |> see "sam"
                        |> .theft
                        |> Expect.equal Nothing
            , test "and when somebody in the story is removed" <|
                \_ ->
                    lobby
                        |> finishes "maya" 2
                        |> at 20000 "maya" (StealHat 2 4)
                        |> at 21000 host (RemovePlayer 4)
                        |> see "sam"
                        |> .theft
                        |> Expect.equal Nothing
            , test "the victim knows who to blame until they steal something themselves" <|
                \_ ->
                    let
                        robbed =
                            lobby |> finishes "maya" 2 |> finishes "jo" 4 |> at 20000 "maya" (StealHat 2 4)

                        blames room =
                            see "jo" room |> .mine |> List.filterMap .robbed
                    in
                    ( blames robbed, robbed |> at 21000 "jo" (StealHat 4 1) |> blames )
                        |> Expect.equal ( [ { by = 2, hat = CaptainsCap } ], [] )
            , test "the shared screen gives the thief's voice away" <|
                \_ ->
                    let
                        before =
                            lobby |> finishes "maya" 2

                        after =
                            before |> at 20000 "maya" (StealHat 2 4)
                    in
                    ( Sounds.between { shared = True } (see host before) (see host after)
                    , Sounds.between { shared = False } (see "jo" before) (see "jo" after)
                    )
                        |> Expect.equal ( [ Voice 2 0 ], [] )
            ]
        ]
