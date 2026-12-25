module ThingsTests exposing (suite)

import Dict
import Expect
import Game exposing (Action(..), Mode(..), Phase(..), Room)
import Prompts
import RoomView exposing (RoomView)
import Set
import Test exposing (Test, describe, test)
import Things exposing (Action(..), Stage(..))
import ThingsView exposing (Moment(..), ThingsView)


host : String
host =
    "host-phone"


at : String -> Game.Action -> Room -> Room
at session =
    Game.apply { now = 0, session = session, hostHere = True, here = [] }


things : String -> Things.Action -> Room -> Room
things session action =
    at session (InThings action)


{-| Dillon 1 (host), Maya 2, Sam 3, and Grandma 4 who shares Sam's phone.
-}
lobby : Room
lobby =
    Game.newRoom { code = "ABCD", now = 1000, session = host }
        |> at host (Join "Dillon" 0)
        |> at "maya" (Join "Maya" 0)
        |> at "sam" (Join "Sam" 0)
        |> at "sam" (Join "Grandma" 0)


started : Room
started =
    lobby |> at host (ChooseMode Things) |> at host StartGame


{-| Maya judges, everyone is writing.
-}
writing : Room
writing =
    started |> things "maya" ClaimJudge |> things "maya" (PickPrompt "Things in a drawer")


answered : Room
answered =
    writing
        |> things host (WriteAnswer 1 "string")
        |> things "maya" (WriteAnswer 2 "keys")
        |> things "sam" (WriteAnswer 3 "batteries")
        |> things "sam" (WriteAnswer 4 "coupons")


reading : Room
reading =
    answered |> things "maya" StartReading


state : Room -> Maybe Things.State
state room =
    case room.phase of
        PlayingThings game ->
            Just game.state

        _ ->
            Nothing


stage : Room -> String
stage room =
    case Maybe.map .stage (state room) of
        Just (Choosing _) ->
            "choosing"

        Just (Writing _) ->
            "writing"

        Just (Reading _) ->
            "reading"

        Just Over ->
            "over"

        Nothing ->
            "not things"


points : Int -> Room -> Int
points id room =
    state room |> Maybe.andThen (.points >> Dict.get id) |> Maybe.withDefault 0


seen : String -> Room -> RoomView
seen session =
    RoomView.forPhone { now = 0, session = session, here = Set.fromList [ host, "maya", "sam" ] }


seenThings : String -> Room -> Maybe ThingsView
seenThings session =
    seen session >> .things


answersSeen : String -> Room -> List ThingsView.AnswerView
answersSeen session room =
    case Maybe.map .moment (seenThings session room) of
        Just (ReadingAnswers r) ->
            r.answers

        _ ->
            []


{-| The number on the card with this text, as the judge sees it.
-}
card : String -> Room -> Int
card text room =
    answersSeen "maya" room |> List.filter (.text >> (==) text) |> List.head |> Maybe.map .id |> Maybe.withDefault -1


award : String -> Maybe Int -> Room -> Room
award text who room =
    things "maya" (Award (card text room) who) room


suite : Test
suite =
    describe "Things"
        [ describe "Choosing the game"
            [ test "a new room plays Fishbowl" <|
                \_ -> Expect.equal Fishbowl lobby.mode
            , test "only a host can switch" <|
                \_ -> Expect.equal Fishbowl (lobby |> at "maya" (ChooseMode Things)).mode
            , test "switching keeps words already written" <|
                \_ ->
                    lobby
                        |> at "maya" (SetWord 2 0 "Karaoke")
                        |> at host (ChooseMode Things)
                        |> at host (ChooseMode Fishbowl)
                        |> .players
                        |> Dict.get 2
                        |> Maybe.andThen (.words >> List.head)
                        |> Expect.equal (Just "Karaoke")
            , test "the game can't change once it has started" <|
                \_ -> Expect.equal Things (started |> at host (ChooseMode Fishbowl)).mode
            , test "Things starts without any words" <|
                \_ -> Expect.equal "choosing" (stage started)
            , test "Things needs three players" <|
                \_ ->
                    lobby
                        |> at host (RemovePlayer 4)
                        |> at host (RemovePlayer 3)
                        |> at host (ChooseMode Things)
                        |> at host StartGame
                        |> .phase
                        |> Expect.equal Lobby
            , test "switching after a game goes to the other game's lobby" <|
                \_ ->
                    let
                        switched =
                            reading |> at host (SwitchTo Fishbowl)
                    in
                    Expect.equal ( Lobby, Fishbowl ) ( switched.phase, switched.mode )
            , test "playing again starts a fresh game with the same people" <|
                \_ ->
                    let
                        again =
                            reading |> award "string" (Just 3) |> things host Finish |> at host PlayAgain
                    in
                    Expect.equal ( "choosing", 0 ) ( stage again, points 3 again )
            ]
        , describe "The judge"
            [ test "someone is suggested, and it moves on each round" <|
                \_ ->
                    let
                        judge room =
                            seenThings host room |> Maybe.andThen .judge

                        next =
                            started
                                |> things host ClaimJudge
                                |> things host (PickPrompt "Things")
                                |> things host (WriteAnswer 1 "a")
                                |> things host StartReading
                                |> things host NextPrompt
                    in
                    Expect.equal ( Just 1, Just 2 ) ( judge started, judge next )
            , test "anyone can take it before the prompt is picked" <|
                \_ ->
                    started
                        |> things "maya" ClaimJudge
                        |> seenThings "maya"
                        |> Maybe.map (\v -> ( v.judge, v.judgeHere ))
                        |> Expect.equal (Just ( Just 2, True ))
            , test "a player can't grab the answers mid-round, but a host can rescue them" <|
                \_ ->
                    Expect.equal ( 0, 4 )
                        ( List.length (answersSeen "sam" (reading |> things "sam" ClaimJudge))
                        , List.length (answersSeen host (reading |> things host ClaimJudge))
                        )
            , test "a host can hand judging to someone else's phone" <|
                \_ -> Expect.equal 4 (List.length (answersSeen "sam" (reading |> things host (SetJudge 3))))
            , test "only the judge or a host picks the prompt" <|
                \_ -> Expect.equal "choosing" (stage (started |> things "maya" ClaimJudge |> things "sam" (PickPrompt "Things")))
            , test "a blank prompt is ignored" <|
                \_ -> Expect.equal "choosing" (stage (started |> things "maya" ClaimJudge |> things "maya" (PickPrompt "  ")))
            , test "three different prompts are offered, and asking again gives new ones" <|
                \_ ->
                    let
                        options room =
                            case Maybe.map .moment (seenThings "maya" room) of
                                Just (ChoosingPrompt list) ->
                                    list

                                _ ->
                                    []

                        first =
                            started |> things "maya" ClaimJudge

                        second =
                            first |> things "maya" OtherPrompts
                    in
                    Expect.equal 6 (Set.size (Set.fromList (options first ++ options second)))
            , test "removing the suggested judge suggests someone else" <|
                \_ ->
                    started
                        |> at host (RemovePlayer 1)
                        |> seenThings "maya"
                        |> Maybe.andThen .judge
                        |> Expect.equal (Just 2)
            ]
        , describe "Writing"
            [ test "you can't answer for someone else's phone, even as host" <|
                \_ ->
                    case Maybe.map .moment (seenThings "maya" (writing |> things host (WriteAnswer 2 "hacked"))) of
                        Just (WritingAnswers w) ->
                            Expect.equal [] w.done

                        _ ->
                            Expect.fail "should be writing"
            , test "a blank answer doesn't count" <|
                \_ ->
                    case Maybe.map .moment (seenThings "maya" (writing |> things "maya" (WriteAnswer 2 "   "))) of
                        Just (WritingAnswers w) ->
                            Expect.equal [] w.done

                        _ ->
                            Expect.fail "should be writing"
            , test "nobody else's answer reaches a phone, and a finished one is hidden on a shared phone" <|
                \_ ->
                    case Maybe.map .moment (seenThings "sam" (writing |> things host (WriteAnswer 1 "string") |> things "sam" (WriteAnswer 3 "batteries"))) of
                        Just (WritingAnswers w) ->
                            Expect.equal
                                ( [ { id = 3, text = "", done = True }, { id = 4, text = "", done = False } ], [ 1, 3 ] )
                                ( w.mine, w.done )

                        _ ->
                            Expect.fail "should be writing"
            , test "editing brings your own answer back" <|
                \_ ->
                    case Maybe.map .moment (seenThings "sam" (answered |> things "sam" (EditAnswer 3))) of
                        Just (WritingAnswers w) ->
                            Expect.equal [ "batteries", "" ] (List.map .text w.mine)

                        _ ->
                            Expect.fail "should be writing"
            , test "reading can start without stragglers, leaving out unfinished answers" <|
                \_ ->
                    writing
                        |> things host (WriteAnswer 1 "string")
                        |> things "sam" (WriteAnswer 3 "batteries")
                        |> things "sam" (EditAnswer 3)
                        |> things "maya" StartReading
                        |> answersSeen "maya"
                        |> List.map .text
                        |> Expect.equal [ "string" ]
            , test "reading can't start with nothing to read" <|
                \_ -> Expect.equal "writing" (stage (writing |> things "maya" StartReading))
            , test "an ordinary player can't start the reading" <|
                \_ -> Expect.equal "writing" (stage (answered |> things "sam" StartReading))
            ]
        , describe "Reading"
            [ test "only the judge's phone gets the answers" <|
                \_ ->
                    Expect.equal [ 4, 0, 0 ]
                        (List.map (\s -> List.length (answersSeen s reading)) [ "maya", host, "sam" ])
            , test "the judge isn't told who wrote what until it is guessed" <|
                \_ ->
                    let
                        guessedOne =
                            reading |> award "string" (Just 3)
                    in
                    Expect.equal ( [ Nothing, Nothing, Nothing, Nothing ], [ Just 1 ] )
                        ( List.map .writtenBy (answersSeen "maya" reading)
                        , List.filterMap (\a -> Maybe.map Just a.writtenBy) (answersSeen "maya" guessedOne)
                        )
            , test "card numbers follow the shuffled order, so they don't give away the writer" <|
                \_ -> Expect.equal [ 1, 2, 3, 4 ] (List.map .id (answersSeen "maya" reading))
            , test "the order is shuffled" <|
                \_ ->
                    let
                        again _ room =
                            room
                                |> things "maya" NextPrompt
                                |> things "maya" ClaimJudge
                                |> things "maya" (PickPrompt "Things")
                                |> things host (WriteAnswer 1 "1")
                                |> things "maya" (WriteAnswer 2 "2")
                                |> things "sam" (WriteAnswer 3 "3")
                                |> things "sam" (WriteAnswer 4 "4")
                                |> things "maya" StartReading

                        orders =
                            List.range 1 8
                                |> List.foldl (\i ( room, found ) -> ( again i room, String.concat (List.map .text (answersSeen "maya" (again i room))) :: found )) ( reading, [] )
                                |> Tuple.second
                    in
                    Expect.greaterThan 2 (Set.size (Set.fromList orders))
            , test "the guesser gets the point, not the writer" <|
                \_ ->
                    let
                        room =
                            reading |> award "string" (Just 3)
                    in
                    Expect.equal ( 1, 0 ) ( points 3 room, points 1 room )
            , test "the judge can guess too" <|
                \_ -> Expect.equal 1 (points 2 (reading |> award "string" (Just 2)))
            , test "tapping the same person twice counts once" <|
                \_ -> Expect.equal 1 (points 3 (reading |> award "string" (Just 3) |> award "string" (Just 3)))
            , test "changing who got it moves the point" <|
                \_ ->
                    let
                        room =
                            reading |> award "string" (Just 3) |> award "string" (Just 4)
                    in
                    Expect.equal ( 0, 1 ) ( points 3 room, points 4 room )
            , test "clearing it takes the point back and hides the writer again" <|
                \_ ->
                    let
                        room =
                            reading |> award "string" (Just 3) |> award "string" Nothing
                    in
                    Expect.equal ( 0, [] ) ( points 3 room, List.filterMap .writtenBy (answersSeen "maya" room) )
            , test "ordinary players can't hand out points" <|
                \_ -> Expect.equal 0 (points 3 (reading |> things "sam" (Award 1 (Just 3))))
            , test "everyone sees how many are left" <|
                \_ ->
                    case Maybe.map .moment (seenThings host (reading |> award "string" (Just 3))) of
                        Just (ReadingAnswers r) ->
                            Expect.equal ( 4, 3 ) ( r.total, r.left )

                        _ ->
                            Expect.fail "should be reading"
            , test "points carry into the next round" <|
                \_ ->
                    let
                        room =
                            reading |> award "string" (Just 3) |> things "maya" NextPrompt
                    in
                    Expect.equal ( "choosing", 1 ) ( stage room, points 3 room )
            , test "tapping next round twice moves on once" <|
                \_ ->
                    reading
                        |> things "maya" NextPrompt
                        |> things "maya" NextPrompt
                        |> state
                        |> Maybe.map .round
                        |> Expect.equal (Just 2)
            ]
        , describe "Fixing things"
            [ test "undo steps back out of the next round" <|
                \_ ->
                    let
                        room =
                            reading |> award "string" (Just 3) |> things "maya" NextPrompt |> at host Undo
                    in
                    Expect.equal ( "reading", 1 ) ( stage room, points 3 room )
            , test "undo brings a finished game back" <|
                \_ -> Expect.equal "reading" (stage (reading |> things host Finish |> at host Undo))
            , test "undoing a point change doesn't lose answers written since" <|
                \_ ->
                    let
                        room =
                            writing
                                |> things host (AdjustPoints 3 1)
                                |> things "sam" (WriteAnswer 3 "batteries")
                                |> at host Undo
                    in
                    case Maybe.map .moment (seenThings host room) of
                        Just (WritingAnswers w) ->
                            Expect.equal ( [ 3 ], 0 ) ( w.done, points 3 room )

                        _ ->
                            Expect.fail "should be writing"
            , test "undo leaves the answers with the phone that is judging now" <|
                \_ ->
                    reading
                        |> award "string" (Just 3)
                        |> things host ClaimJudge
                        |> at host Undo
                        |> answersSeen host
                        |> List.length
                        |> Expect.equal 4
            , test "a prompt that falls flat can be swapped" <|
                \_ -> Expect.equal "choosing" (stage (answered |> things "maya" ChangePrompt))
            , test "someone who joins late can still answer" <|
                \_ ->
                    case Maybe.map .moment (seenThings "jo" (writing |> at "jo" (Join "Jo" 0) |> things "jo" (WriteAnswer 5 "tape"))) of
                        Just (WritingAnswers w) ->
                            Expect.equal [ 5 ] w.done

                        _ ->
                            Expect.fail "should be writing"
            ]
        , test "every prompt is different" <|
            \_ -> Expect.equal (List.length Prompts.all) (Set.size (Set.fromList Prompts.all))
        ]
