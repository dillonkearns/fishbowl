module UpgradeTests exposing (suite)

{-| Rooms saved by the last version before the crown, upgraded and then
read by the app as it is now, the way a deploy does it. Everything here is about
rooms that were in the middle of something.
-}

import Deep
import Dict exposing (Dict)
import Evergreen.Migrate.V16
import Evergreen.V14.Awards
import Evergreen.V14.Deep
import Evergreen.V14.Game
import Evergreen.V14.Hats
import Evergreen.V14.Rides
import Evergreen.V14.TeamColor
import Evergreen.V14.Things
import Evergreen.V14.Types
import Evergreen.V16.Types
import Expect exposing (Expectation)
import Game exposing (Action(..), Phase(..), Room)
import Hats
import Lamdera.Migrations exposing (ModelMigration(..), MsgMigration(..))
import Lamdera.Wire3 as Wire
import Random
import Rides
import RoomView
import Set
import TeamColor
import Test exposing (Test, describe, test)
import Things
import Types



-- ROOMS FROM BEFORE
--
-- The last version was 15, which kept its rooms in the same types as 14.


host : String
host =
    "host-phone"


{-| Dillon 1, Maya 2, Sam 3 and Rosa 4, each on their own phone. Maya has stolen
Dillon's bowler, and they have all won games before.
-}
saved : Evergreen.V14.Game.Mode -> Evergreen.V14.Game.Phase -> Evergreen.V14.Game.Room
saved mode phase =
    let
        player id name session won hat =
            ( id
            , { name = name
              , emblem = id
              , team = modBy 2 (id - 1)
              , session = session
              , words = [ name ++ "'s word", name ++ "'s other word" ]
              , finalized = True
              , finishedAt = Just (1000 * id)
              , cluesGiven = 1
              , wins = won
              , shows = 3
              , showedAt = 500
              , title = Just Evergreen.V14.Awards.EvilGenius
              , hat = hat
              , hatAt = 400
              , hatMoves = 2
              , stoleAt = 300
              , robbed = Nothing
              }
            )
    in
    { code = "ABCD"
    , createdAt = 1000
    , mode = mode
    , hosts = Set.singleton host
    , wordsPerPlayer = 2
    , wordSet = 4
    , teamNames = [ "Team Coral", "The Barnacles" ]
    , teamBehindStarts = True
    , players =
        Dict.fromList
            [ player 1 "Dillon" host 1 Nothing |> Tuple.mapSecond (\p -> { p | robbed = Just { by = 2, hat = Evergreen.V14.Hats.Bowler } })
            , player 2 "Maya" "maya" 2 (Just Evergreen.V14.Hats.Bowler)
            , player 3 "Sam" "sam" 0 (Just Evergreen.V14.Hats.PirateHat)
            , player 4 "Rosa" "rosa" 5 Nothing
            ]
    , nextPlayerId = 5
    , phase = phase
    , history = []
    , seed = Random.initialSeed 7
    , promptsSeen = Set.singleton "an old prompt"
    , pairsSeen = Set.singleton "an old pair"
    , firstTo = 7
    , theft = Just { thief = 2, victim = 1, hat = Evergreen.V14.Hats.Bowler }
    , thefts = 6
    , rides = Dict.fromList [ ( 0, Evergreen.V14.Rides.Bathtub ), ( 1, Evergreen.V14.Rides.SantasSleigh ) ]
    , colors = [ Evergreen.V14.TeamColor.Coral, Evergreen.V14.TeamColor.Flamingo ]
    }


{-| Round 2, which Dillon judges. Sam has been caught by Maya, who is still up.
-}
reading : Evergreen.V14.Things.Round
reading =
    { prompt = "Things you shouldn't juggle"
    , answers =
        [ { id = 1, by = 3, text = "Eels", guessedBy = Just 2 }
        , { id = 2, by = 4, text = "Ladders", guessedBy = Nothing }
        , { id = 3, by = 1, text = "Soup", guessedBy = Nothing }
        , { id = 4, by = 2, text = "Glitter", guessedBy = Nothing }
        ]
    , latest = Just 1
    , turn = Just 2
    , haul = [ 3 ]
    , bonus = Nothing
    , slip = Nothing
    }


inThings : Evergreen.V14.Things.Stage -> Evergreen.V14.Game.Room
inThings stage =
    let
        read round card by guessedBy place text =
            { round = round, card = card, by = by, guessedBy = guessedBy, place = place, text = Just text, judge = round == 2 && by == 1 }

        now =
            { round = 2
            , judge = Just 1
            , judgeSession = Just host
            , judged = Dict.fromList [ ( 4, 1 ) ]
            , points = Dict.fromList [ ( 2, 3 ), ( 3, 1 ), ( 4, 1 ) ]
            , log =
                [ read 2 1 3 (Just 2) 1 "Eels"
                , read 2 2 4 Nothing 0 "Ladders"
                , read 2 3 1 Nothing 0 "Soup"
                , read 2 4 2 Nothing 0 "Glitter"
                , read 1 1 1 (Just 2) 1 "A nap"
                ]
            , stage = stage
            }

        -- Before Maya caught Sam.
        before =
            { now
                | points = Dict.fromList [ ( 2, 2 ), ( 3, 1 ), ( 4, 1 ) ]
                , stage =
                    Evergreen.V14.Things.Reading
                        { reading
                            | answers = List.map (\answer -> { answer | guessedBy = Nothing }) reading.answers
                            , latest = Nothing
                            , haul = []
                        }
            }
    in
    saved Evergreen.V14.Game.Things
        (Evergreen.V14.Game.PlayingThings
            { state = now
            , history = [ before ]
            , seen = Set.fromList [ "an old prompt", reading.prompt ]
            , seed = Random.initialSeed 8
            }
        )


{-| Maya is giving clues in round 2, with one word guessed this turn.
-}
inFishbowl : Evergreen.V14.Game.Room
inFishbowl =
    let
        solved word team round turn by =
            { word = word, team = team, round = round, turn = turn, by = Just by, ms = Just 4000, into = Just 9000, left = Just 51000 }

        now =
            { round = 2
            , words = Dict.fromList [ ( 1, { text = "Anchor", by = 1 } ), ( 2, { text = "Kazoo", by = 2 } ), ( 3, { text = "Gravy", by = 3 } ) ]
            , bowl = [ 3, 1 ]
            , solved = [ solved 2 1 2 5 2, solved 1 0 1 2 1, solved 2 1 1 3 2, solved 3 1 1 3 2 ]
            , adjustments = Dict.fromList [ ( 0, 2 ) ]
            , upTeam = 1
            , upNext = Nothing
            , nextTurnMs = 60000
            , turnCount = 5
            , lastTurn = Just { turn = { id = 4, session = host, player = Just 1, team = 0, clock = Evergreen.V14.Game.Paused 0 }, inPlay = Just 3, round = 1 }
            , stage = Evergreen.V14.Game.Guessing { id = 5, session = "maya", player = Just 2, team = 1, clock = Evergreen.V14.Game.Paused 42000 }
            , wordTimes = Dict.fromList [ ( 1, 8000 ) ]
            , wordSince = 45000
            , turnFrom = 60000
            , skips = Dict.fromList [ ( 1, 2 ) ]
            , dares = [ "Hum it", "One foot" ]
            , offer = Nothing
            , taken = [ { dare = "Whisper", points = 2, from = 1, team = 0, player = Just 1, turn = 2, round = 1, kept = Just True } ]
            }

        room =
            saved Evergreen.V14.Game.Fishbowl (Evergreen.V14.Game.Playing now)
    in
    { room | history = [ { now | stage = Evergreen.V14.Game.Between, turnCount = 4 } ] }


{-| Maya's team has dived for the depth she is hiding at, and the light is next.
-}
inDeep : Evergreen.V14.Game.Room
inDeep =
    let
        now =
            { clue = 3
            , hider = Just 2
            , team = 1
            , light = 0
            , hiderSession = Just "maya"
            , hid = Dict.fromList [ ( 1, 1 ), ( 2, 1 ) ]
            , pair = { top = "Useless", bottom = "Useful" }
            , at = 60
            , adjustments = Dict.fromList [ ( 1, 1 ) ]
            , log = [ { clue = 1, team = 0, light = 1, hider = Just 1, at = 20, dive = 20, up = True, points = 4, bonus = 0, diver = Just 3, bearer = Just 2, ms = Just 7000 } ]
            , grabs = Dict.fromList [ ( 4, 2 ) ]
            , stage = Evergreen.V14.Deep.Pointing { dive = 50, diver = Just 4, ms = Just 6000 }
            }
    in
    saved Evergreen.V14.Game.DeepDown
        (Evergreen.V14.Game.PlayingDeep
            { state = now
            , history = [ { now | stage = Evergreen.V14.Deep.Diving { aim = 50, since = 2000 } } ]
            , seen = Set.singleton "Useless"
            , seed = Random.initialSeed 9
            }
        )



-- THE UPGRADE


{-| Save it as the old version did, read that, upgrade it, save it again, and read it
with the types the app has now. The last step only works if the snapshot in
Evergreen/V16 is the same as those types.
-}
upgraded : Evergreen.V14.Types.BackendModel -> Maybe Types.BackendModel
upgraded old =
    Wire.bytesEncode (Evergreen.V14.Types.w3_encode_BackendModel old)
        |> Wire.bytesDecode Evergreen.V14.Types.w3_decode_BackendModel
        |> Maybe.andThen
            (\read ->
                case Evergreen.Migrate.V16.backendModel read of
                    ModelMigrated ( new, _ ) ->
                        Just new

                    _ ->
                        Nothing
            )
        |> Maybe.map (Evergreen.V16.Types.w3_encode_BackendModel >> Wire.bytesEncode)
        |> Maybe.andThen (Wire.bytesDecode Types.w3_decode_BackendModel)


asked : Evergreen.V14.Types.ToBackend -> Maybe Types.ToBackend
asked old =
    case Evergreen.Migrate.V16.toBackend old of
        MsgMigrated ( new, _ ) ->
            Evergreen.V16.Types.w3_encode_ToBackend new |> Wire.bytesEncode |> Wire.bytesDecode Types.w3_decode_ToBackend

        _ ->
            Nothing


{-| What to expect of a room after the upgrade.
-}
after : Evergreen.V14.Game.Room -> (Room -> Expectation) -> Expectation
after room expect =
    case upgraded { rooms = Dict.singleton "ABCD" room, phones = Dict.empty, roomsMade = 1 } |> Maybe.andThen (.rooms >> Dict.get "ABCD") of
        Just new ->
            expect new

        Nothing ->
            Expect.fail "The app can't read the room after the upgrade."


at : Action -> Room -> Room
at =
    Game.apply { now = 0, session = host, hostHere = True, here = [] }


things : (Things.Game -> a) -> Room -> Maybe a
things get room =
    case room.phase of
        PlayingThings game ->
            Just (get game)

        _ ->
            Nothing


points : Room -> Maybe (Dict Int Int)
points =
    things (.state >> .points)


wins : Room -> List Int
wins =
    .players >> Dict.values >> List.map .wins


suite : Test
suite =
    describe "Rooms saved before the crown"
        [ test "every room, phone and count carries over" <|
            \_ ->
                upgraded
                    { rooms = Dict.fromList [ ( "ABCD", inFishbowl ), ( "WXYZ", inDeep ) ]
                    , phones = Dict.fromList [ ( "client", { session = host, room = Just "ABCD" } ) ]
                    , roomsMade = 12
                    }
                    |> Maybe.map (\model -> ( Dict.keys model.rooms, model.phones, model.roomsMade ))
                    |> Expect.equal (Just ( [ "ABCD", "WXYZ" ], Dict.fromList [ ( "client", { session = host, room = Just "ABCD", screen = False } ) ], 12 ))
        , test "what a phone asks for during the upgrade still gets through" <|
            \_ ->
                [ Evergreen.V14.Types.CreateRoom, Evergreen.V14.Types.OpenRoom "ABCD", Evergreen.V14.Types.Do "ABCD" Evergreen.V14.Game.StartGame ]
                    |> List.map asked
                    |> Expect.equal [ Just Types.CreateRoom, Just (Types.OpenRoom "ABCD"), Just (Types.Do "ABCD" StartGame) ]
        , test "people keep their wins, hats, words and titles, and nobody has the crown yet" <|
            \_ ->
                after (saved Evergreen.V14.Game.Things Evergreen.V14.Game.Lobby)
                    (Expect.all
                        [ wins >> Expect.equal [ 1, 2, 0, 5 ]
                        , .players >> Dict.values >> List.map .hat >> Expect.equal [ Nothing, Just Hats.Bowler, Just Hats.PirateHat, Nothing ]
                        , .players >> Dict.get 1 >> Maybe.map (\p -> ( p.robbed, p.words, p.session )) >> Expect.equal (Just ( Just { by = 2, hat = Hats.Bowler }, [ "Dillon's word", "Dillon's other word" ], host ))
                        , .players >> Dict.values >> List.all (\p -> p.title /= Nothing) >> Expect.equal True
                        , .crown >> Expect.equal Nothing
                        ]
                    )
        , test "the room keeps its teams, boats, settings and what it has seen" <|
            \_ ->
                after (saved Evergreen.V14.Game.Things Evergreen.V14.Game.Lobby)
                    (Expect.all
                        [ \room -> Expect.equal ( Game.Things, [ "Team Coral", "The Barnacles" ], [ TeamColor.Coral, TeamColor.Flamingo ] ) ( room.mode, room.teamNames, room.colors )
                        , .rides >> Expect.equal (Dict.fromList [ ( 0, Rides.Bathtub ), ( 1, Rides.SantasSleigh ) ])
                        , \room -> Expect.equal ( 7, 6, 4 ) ( room.firstTo, room.thefts, room.wordSet )
                        , .theft >> Expect.equal (Just { thief = 2, victim = 1, hat = Hats.Bowler })
                        , .promptsSeen >> Expect.equal (Set.singleton "an old prompt")
                        , .pairsSeen >> Expect.equal (Set.singleton "an old pair")
                        , .hosts >> Expect.equal (Set.singleton host)
                        ]
                    )
        , test "a round of Things being read out keeps its points, answers and whose turn it is" <|
            \_ ->
                after (inThings (Evergreen.V14.Things.Reading reading))
                    (Expect.all
                        [ points >> Expect.equal (Just (Dict.fromList [ ( 2, 3 ), ( 3, 1 ), ( 4, 1 ) ]))
                        , wins >> Expect.equal [ 1, 2, 0, 5 ]
                        , things (.state >> .stage) >> Expect.equal (Just (Things.Reading reading))
                        , things (.state >> .log >> List.map .text) >> Expect.equal (Just [ Just "Eels", Just "Ladders", Just "Soup", Just "Glitter", Just "A nap" ])
                        , things (\game -> ( game.state.judge, game.state.judgeSession, game.state.judged )) >> Expect.equal (Just ( Just 1, Just host, Dict.fromList [ ( 4, 1 ) ] ))
                        ]
                    )
        , test "that game can be played to the end, and the winner gets the first crown" <|
            \_ ->
                after (inThings (Evergreen.V14.Things.Reading reading))
                    (at (InThings (Things.GuessedWrong 2))
                        >> at (InThings (Things.GuessedRight 4 4))
                        >> Expect.all
                            [ -- Rosa gets Maya's answer and the judge's with it, and the judge gets one for judging.
                              points >> Expect.equal (Just (Dict.fromList [ ( 1, 1 ), ( 2, 3 ), ( 3, 1 ), ( 4, 3 ) ]))
                            , at (InThings (Things.AdjustPoints 4 1))
                                >> at (InThings Things.Finish)
                                >> at BackToLobby
                                >> Expect.all
                                    [ .crown >> Expect.equal (Just { on = 4, streak = 1 })
                                    , wins >> Expect.equal [ 1, 2, 0, 6 ]
                                    ]
                            ]
                    )
        , test "and the last guess before the upgrade can be undone" <|
            \_ ->
                after (inThings (Evergreen.V14.Things.Reading reading))
                    (at Undo >> points >> Expect.equal (Just (Dict.fromList [ ( 2, 2 ), ( 3, 1 ), ( 4, 1 ) ])))
        , test "answers still being written are kept, finished or not" <|
            \_ ->
                let
                    writing =
                        { prompt = reading.prompt
                        , answers = Dict.fromList [ ( 2, { text = "Glitter", done = True } ), ( 3, { text = "Ee", done = False } ) ]
                        }
                in
                after (inThings (Evergreen.V14.Things.Writing writing))
                    (things (.state >> .stage) >> Expect.equal (Just (Things.Writing writing)))
        , test "prompts being chosen from are kept" <|
            \_ ->
                after (inThings (Evergreen.V14.Things.Choosing [ "One", "Two" ]))
                    (things (.state >> .stage) >> Expect.equal (Just (Things.Choosing [ "One", "Two" ])))
        , test "a game of Things on its last screen gives its winner the crown" <|
            \_ ->
                after (inThings Evergreen.V14.Things.Over)
                    (Expect.all
                        [ RoomView.forPhone { now = 0, session = host, here = Set.empty, sharedScreen = False }
                            >> .crowning
                            >> Maybe.map .line
                            >> Expect.equal (Just "Maya wins the crown")
                        , at PlayAgain >> Expect.all [ .crown >> Expect.equal (Just { on = 2, streak = 1 }), wins >> Expect.equal [ 1, 3, 0, 5 ] ]
                        ]
                    )
        , test "a turn of Fishbowl keeps its score, words and clock" <|
            \_ ->
                after inFishbowl
                    (\room ->
                        case room.phase of
                            Playing game ->
                                Expect.all
                                    [ \_ -> Expect.equal [ 5, 3 ] [ Game.teamScore 0 game, Game.teamScore 1 game ]
                                    , .stage >> Expect.equal (Game.Guessing { id = 5, session = "maya", player = Just 2, team = 1, clock = Game.Paused 42000 })
                                    , .bowl >> Expect.equal [ 3, 1 ]
                                    , .words >> Dict.values >> List.map .text >> Expect.equal [ "Anchor", "Kazoo", "Gravy" ]
                                    , .solved >> List.length >> Expect.equal 4
                                    , .lastTurn >> Maybe.map .inPlay >> Expect.equal (Just (Just 3))
                                    , .taken >> List.map .kept >> Expect.equal [ Just True ]
                                    , \_ -> room.history |> List.map .turnCount |> Expect.equal [ 4 ]
                                    , \_ -> wins room |> Expect.equal [ 1, 2, 0, 5 ]
                                    ]
                                    game

                            _ ->
                                Expect.fail "The game of Fishbowl is gone."
                    )
        , test "a dive in Deep Down keeps its score, its hiding spot and where they dived" <|
            \_ ->
                after inDeep
                    (\room ->
                        case room.phase of
                            PlayingDeep game ->
                                Expect.all
                                    [ .state >> (\state -> [ Deep.total 0 state, Deep.total 1 state ]) >> Expect.equal [ 4, 1 ]
                                    , .state >> .stage >> Expect.equal (Deep.Pointing { dive = 50, diver = Just 4, ms = Just 6000 })
                                    , .state >> (\state -> ( state.at, state.pair, state.hiderSession )) >> Expect.equal ( 60, { top = "Useless", bottom = "Useful" }, Just "maya" )
                                    , .history >> List.map .stage >> Expect.equal [ Deep.Diving { aim = 50, since = 2000 } ]
                                    , \_ -> wins room |> Expect.equal [ 1, 2, 0, 5 ]
                                    ]
                                    game

                            _ ->
                                Expect.fail "The game of Deep Down is gone."
                    )
        ]
