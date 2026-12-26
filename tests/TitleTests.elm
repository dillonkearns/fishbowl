module TitleTests exposing (suite)

{-| Who gets which title, from the facts of a game written out by hand.
-}

import Awards exposing (Award, Title(..))
import Dict exposing (Dict)
import Expect
import Set
import Test exposing (Test, describe, test)
import Titles


type alias Person =
    { cluesGiven : Int, shows : Int, title : Maybe Title }


type alias Solve =
    { word : Int, round : Int, turn : Int, by : Maybe Int, ms : Maybe Int, into : Maybe Int, left : Maybe Int }


people : Int -> Dict Int Person
people count =
    List.range 1 count |> List.map (\id -> ( id, { cluesGiven = 1, shows = 0, title = Nothing } )) |> Dict.fromList


{-| A word got `into` seconds into a one-minute turn.
-}
got : { by : Int, turn : Int, round : Int, word : Int, into : Float, took : Float } -> Solve
got s =
    { word = s.word
    , round = s.round
    , turn = s.turn
    , by = Just s.by
    , ms = Just (round (s.took * 1000))
    , into = Just (round (s.into * 1000))
    , left = Just (60000 - round (s.into * 1000))
    }


{-| Several words in one turn, at these seconds, none of them hard.
-}
turn : Int -> Int -> List Float -> List Solve
turn id by times =
    List.indexedMap (\i into -> got { by = by, turn = id, round = 2, word = id * 10 + i, into = into, took = 5 }) times


type alias Dared =
    { dare : String, points : Int, player : Maybe Int, kept : Maybe Bool }


type alias Facts =
    { solved : List Solve, words : Dict Int { by : Int, text : String }, wordTimes : Dict Int Int, skips : Dict Int Int, taken : List Dared }


facts : List Solve -> Facts
facts solved =
    { solved = solved, words = Dict.empty, wordTimes = Dict.empty, skips = Dict.empty, taken = [] }


{-| Everything one person could have been given, so that a rule can be tested
without the others getting in its way.
-}
canHave : Title -> List Award -> Maybe ( Int, Int )
canHave title awards =
    List.filter (\award -> award.title == title) awards |> List.head |> Maybe.map (\award -> ( award.player, award.count ))


type alias Read =
    { round : Int, by : Int, guessedBy : Maybe Int, place : Int, text : Maybe String, judge : Bool }


{-| A round of Things: who wrote each answer and who caught them, in the order
they were caught. Nobody is 0.
-}
reads : Int -> List ( Int, Int ) -> List Read
reads round caught =
    List.indexedMap
        (\i ( by, guesser ) ->
            if guesser == 0 then
                { round = round, by = by, guessedBy = Nothing, place = 0, text = Just (answerBy round by), judge = False }

            else
                { round = round, by = by, guessedBy = Just guesser, place = i + 1, text = Just (answerBy round by), judge = False }
        )
        caught


answerBy : Int -> Int -> String
answerBy round by =
    "answer " ++ String.fromInt by ++ " of round " ++ String.fromInt round


played : Int -> List (List ( Int, Int )) -> { round : Int, judged : Dict Int Int, log : List Read }
played round rounds =
    { round = round, judged = Dict.empty, log = List.indexedMap (\i -> reads (i + 1)) rounds |> List.concat }


everybodyOnce : Int -> List Award -> Expect.Expectation
everybodyOnce count awards =
    List.map .player awards |> List.sort |> Expect.equal (List.range 1 count)


{-| What gets said straight after a turn.
-}
remarks : List Test
remarks =
    let
        after id solved =
            Awards.ofTurn id (people 2) (facts solved) |> Maybe.map (\award -> ( award.title, award.count ))
    in
    [ test "a word right at the end" <|
        \_ -> after 1 (turn 1 1 [ 20, 58 ]) |> Expect.equal (Just ( BuzzerBeater, 2 ))
    , test "three in a hurry" <|
        \_ -> after 2 (turn 1 1 [ 5, 15, 30, 45 ] ++ turn 2 2 [ 20, 24, 28 ]) |> Expect.equal (Just ( OnARoll, 8 ))
    , test "beating every turn before it" <|
        \_ -> after 2 (turn 1 1 [ 5, 20 ] ++ turn 2 2 [ 5, 20, 40 ]) |> Expect.equal (Just ( FastestFins, 3 ))
    , test "the first turn isn't a record" <|
        \_ -> after 1 (turn 1 1 [ 5, 20, 40 ]) |> Expect.equal Nothing
    , test "matching the best isn't a record" <|
        \_ -> after 2 (turn 1 1 [ 5, 20, 40 ] ++ turn 2 2 [ 5, 20, 40 ]) |> Expect.equal Nothing
    , test "only about the turn that just ended" <|
        \_ -> after 2 (turn 1 1 [ 20, 58 ] ++ turn 2 2 [ 10 ]) |> Expect.equal Nothing
    , test "a turn with nothing in it goes unmentioned" <|
        \_ -> after 2 (turn 1 1 [ 20, 58 ]) |> Expect.equal Nothing
    , test "every remark has something to say" <|
        \_ ->
            [ SlowBurn, BuzzerBeater, OnARoll, TheCloser, FastestFins ]
                |> List.filter (Titles.remark { count = 1 } >> (==) "")
                |> Expect.equal []
    ]


noRepeats : List Award -> Expect.Expectation
noRepeats awards =
    let
        special =
            List.map (.title >> Titles.name) awards |> List.filter ((/=) (Titles.name NoDrama))
    in
    Set.size (Set.fromList special) |> Expect.equal (List.length special)


fishbowlRules : List Test
fishbowlRules =
    let
        two =
            people 2

        rule name title expected players game =
            test name <| \_ -> Awards.fishbowlOptions players game |> canHave title |> Expect.equal expected
    in
    [ rule "Slow burn: nothing for forty seconds, then three" SlowBurn (Just ( 1, 43 )) two (facts (turn 1 1 [ 43, 46, 50 ]))
    , rule "Not a slow burn: they got one early" SlowBurn Nothing two (facts (turn 1 1 [ 10, 46, 50 ]))
    , rule "Not a slow burn: only one came of it" SlowBurn Nothing two (facts (turn 1 1 [ 43 ]))
    , rule "Buzzer beater: a word in the last three seconds" BuzzerBeater (Just ( 1, 2 )) two (facts (turn 1 1 [ 20, 58 ]))
    , rule "Not a buzzer beater: ten seconds left" BuzzerBeater Nothing two (facts (turn 1 1 [ 50 ]))
    , rule "On a roll: three words in eight seconds" OnARoll (Just ( 2, 8 )) two (facts (turn 1 1 [ 5, 30, 55 ] ++ turn 2 2 [ 5, 20, 24, 28 ]))
    , rule "Fastest fins: most words in one turn" FastestFins (Just ( 2, 4 )) two (facts (turn 1 1 [ 5, 20, 40 ] ++ turn 2 2 [ 5, 20, 24, 28 ]))
    , rule "Mind reader: most words in all" MindReader (Just ( 1, 5 )) two (facts (turn 1 1 [ 5, 20, 40 ] ++ turn 3 1 [ 5, 9 ] ++ turn 2 2 [ 5, 20, 24, 28 ]))
    , rule "Like clockwork: the same number every turn" LikeClockwork (Just ( 1, 2 )) (Dict.insert 1 { cluesGiven = 2, shows = 0, title = Nothing } two) (facts (turn 1 1 [ 5, 40 ] ++ turn 3 1 [ 8, 19 ]))
    , rule "Not clockwork: one turn got nothing" LikeClockwork Nothing (Dict.insert 1 { cluesGiven = 3, shows = 0, title = Nothing } two) (facts (turn 1 1 [ 5, 40 ] ++ turn 3 1 [ 8, 19 ]))
    , rule "Mostly harmless: gave clues to no effect" MostlyHarmless (Just ( 2, 0 )) two (facts (turn 1 1 [ 5, 40 ]))
    , rule "Secret weapon: never gave clues" SecretWeapon (Just ( 2, 0 )) (Dict.insert 2 { cluesGiven = 0, shows = 0, title = Nothing } two) (facts (turn 1 1 [ 5, 40 ]))
    , rule "Show pony: kept tapping their creature" ShowPony (Just ( 2, 7 )) (Dict.insert 2 { cluesGiven = 1, shows = 7, title = Nothing } two) (facts (turn 1 1 [ 5 ]))
    , rule "Clean plate: plenty of words and no skips" CleanPlate (Just ( 1, 5 )) two (facts (turn 1 1 [ 5, 9, 12, 30, 40 ]))
    , rule "Quick catch: the fastest word nobody had seen before"
        QuickCatch
        (Just ( 1, 2 ))
        two
        (facts [ got { by = 1, turn = 1, round = 1, word = 1, into = 2, took = 2 }, got { by = 2, turn = 2, round = 2, word = 1, into = 1, took = 3 } ])
    , rule "The closer: cracked a hard one"
        TheCloser
        (Just ( 1, 34 ))
        two
        (facts [ got { by = 1, turn = 3, round = 1, word = 1, into = 4, took = 34 } ])
    , test "Picky eater: skipped the most" <|
        \_ ->
            let
                game =
                    facts (turn 1 1 [ 5 ])
            in
            Awards.fishbowlOptions two { game | skips = Dict.fromList [ ( 1, 2 ), ( 2, 5 ) ] } |> canHave PickyEater |> Expect.equal (Just ( 2, 5 ))
    , test "Evil genius wrote the hardest word, and soft touch the easiest" <|
        \_ ->
            let
                game =
                    facts (turn 1 1 [ 5 ])

                options =
                    Awards.fishbowlOptions two
                        { game
                            | words = Dict.fromList [ ( 1, { by = 1, text = "Karaoke" } ), ( 2, { by = 2, text = "Karaoke" } ), ( 3, { by = 1, text = "Karaoke" } ) ]
                            , wordTimes = Dict.fromList [ ( 1, 3000 ), ( 2, 48000 ), ( 3, 9000 ) ]
                        }
            in
            ( canHave EvilGenius options, canHave SoftTouch options ) |> Expect.equal ( Just ( 2, 48 ), Just ( 1, 3 ) )
    ]


thingsRules : List Test
thingsRules =
    let
        rule name title expected game =
            test name <| \_ -> Awards.thingsOptions (people 4) game |> canHave title |> Expect.equal expected
    in
    [ rule "Open book: caught first" OpenBook (Just ( 3, 2 )) (played 3 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 4 ), ( 4, 3 ) ], [ ( 3, 1 ), ( 1, 2 ), ( 2, 4 ), ( 4, 1 ) ] ])
    , rule "Poker face: caught last" PokerFace (Just ( 4, 2 )) (played 3 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 4 ), ( 4, 3 ) ], [ ( 3, 1 ), ( 1, 2 ), ( 2, 4 ), ( 4, 1 ) ] ])
    , rule "Poker face: caught last, with one person left standing" PokerFace (Just ( 2, 1 )) (played 2 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 0 ) ] ])
    , rule "No poker face when the round was cut short" PokerFace Nothing (played 2 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 0 ), ( 4, 0 ) ] ])
    , rule "Ghost: the last round counts if it was finished" Ghost (Just ( 1, 1 )) (played 1 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 0 ) ] ])
    , test "The judge's answer can't be guessed, so it isn't a ghost" <|
        \_ ->
            let
                game =
                    played 2 [ [ ( 3, 1 ), ( 2, 1 ), ( 4, 0 ) ] ]
            in
            Awards.thingsOptions (people 4) { game | log = List.map (\read -> { read | judge = read.by == 4 }) game.log }
                |> canHave Ghost
                |> Expect.equal Nothing
    , rule "Ghost: never caught" Ghost (Just ( 4, 1 )) (played 2 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 3 ), ( 4, 0 ) ] ])
    , rule "No ghost when the last round was cut short" Ghost Nothing (played 1 [ [ ( 3, 1 ), ( 2, 0 ), ( 1, 0 ), ( 4, 0 ) ] ])
    , rule "Bloodhound: most right guesses" Bloodhound (Just ( 1, 3 )) (played 2 [ [ ( 3, 1 ), ( 2, 1 ), ( 4, 1 ), ( 1, 2 ) ] ])
    , rule "Wide net: caught three different people" WideNet (Just ( 1, 3 )) (played 2 [ [ ( 3, 1 ), ( 2, 1 ), ( 4, 1 ), ( 1, 2 ) ] ])
    , rule "Knows too much: caught the same person again" KnowsTooMuch (Just ( 1, 2 )) (played 3 [ [ ( 3, 1 ), ( 2, 4 ) ], [ ( 3, 1 ), ( 2, 3 ) ] ])
    , rule "Household name: caught by different people" HouseholdName (Just ( 3, 2 )) (played 3 [ [ ( 3, 1 ), ( 2, 4 ) ], [ ( 3, 2 ), ( 2, 4 ) ] ])
    , rule "Quick draw: first to guess" QuickDraw (Just ( 1, 2 )) (played 3 [ [ ( 3, 1 ), ( 2, 4 ) ], [ ( 2, 1 ), ( 3, 4 ) ] ])
    , rule "Fashionably late: missed a prompt" FashionablyLate (Just ( 4, 1 )) (played 3 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 2 ), ( 4, 2 ) ], [ ( 3, 1 ), ( 2, 1 ), ( 1, 2 ) ] ])
    , rule "Here for the snacks: guessed nobody" HereForTheSnacks (Just ( 4, 0 )) (played 2 [ [ ( 3, 1 ), ( 2, 3 ), ( 1, 2 ), ( 4, 2 ) ] ])
    , test "Knows too much says who" <|
        \_ ->
            Awards.thingsOptions (people 4) (played 3 [ [ ( 3, 1 ), ( 2, 4 ) ], [ ( 3, 1 ), ( 2, 3 ) ] ])
                |> List.filter (\award -> award.title == KnowsTooMuch)
                |> List.map .other
                |> Expect.equal [ Just 3 ]
    , test "Titles quote the answer that earned them" <|
        \_ ->
            Awards.thingsOptions (people 4) (played 3 [ [ ( 3, 1 ), ( 2, 4 ), ( 1, 2 ) ], [ ( 3, 1 ), ( 2, 3 ), ( 1, 4 ) ] ])
                |> List.filter (\award -> List.member award.title [ PokerFace, OpenBook, QuickDraw, Bloodhound, KnowsTooMuch ])
                |> List.map (\award -> ( award.title, award.word ))
                |> Expect.equal
                    [ ( PokerFace, Just "answer 1 of round 2" )
                    , ( OpenBook, Just "answer 3 of round 2" )
                    , ( QuickDraw, Just "answer 3 of round 1" )
                    , ( Bloodhound, Just "answer 3 of round 1" )
                    , ( Bloodhound, Just "answer 2 of round 1" )
                    , ( KnowsTooMuch, Just "answer 3 of round 1" )
                    ]
    , test "An answer nobody guessed stays a secret" <|
        \_ ->
            Awards.thingsOptions (people 4) (played 2 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 3 ), ( 4, 0 ) ] ])
                |> List.filter (\award -> award.title == Ghost || award.word == Just (answerBy 1 4))
                |> List.map (\award -> ( award.title, award.word ))
                |> Expect.equal [ ( Ghost, Nothing ) ]
    , test "Says the answer after the fact" <|
        \_ ->
            List.map (\( title, count ) -> Titles.deed { count = count, other = "Sam", word = Just "Old string" } title) [ ( PokerFace, 1 ), ( OpenBook, 2 ), ( QuickDraw, 1 ), ( Bloodhound, 3 ), ( KnowsTooMuch, 2 ) ]
                |> Expect.equal
                    [ "was the last one caught. “Old string” nearly got away"
                    , "was the first one caught, twice. “Old string” gave it away"
                    , "got the first guess of the round. Saw right through “Old string”"
                    , "sniffed out 3 answers, including “Old string”"
                    , "caught Sam twice, including for “Old string”"
                    ]
    , test "Here comes the judge" <|
        \_ ->
            let
                game =
                    played 4 [ [ ( 3, 1 ), ( 2, 3 ) ] ]
            in
            Awards.thingsOptions (people 4) { game | judged = Dict.fromList [ ( 1, 1 ), ( 2, 2 ) ] } |> canHave HereComesTheJudge |> Expect.equal (Just ( 2, 2 ))
    ]


dares : List Test
dares =
    let
        after taken =
            let
                played_ =
                    facts (turn 1 1 [ 5 ])
            in
            Awards.fishbowlOptions (people 3) { played_ | taken = taken }

        holder title =
            after >> List.filter (\award -> award.title == title) >> List.map (\award -> ( award.player, award.word ))

        robot =
            { dare = "Be a robot", points = 1, player = Just 1, kept = Just True }
    in
    [ test "keeping up the dare that was worth the most" <|
        \_ ->
            [ robot, { robot | dare = "Sing it", points = 3, player = Just 2 }, { robot | dare = "Whisper it", points = 3, player = Just 3, kept = Just False } ]
                |> holder Daredevil
                |> Expect.equal [ ( 2, Just "Sing it" ) ]
    , test "slipping up on one" <|
        \_ -> [ robot, { robot | player = Just 3, kept = Just False } ] |> holder WorthAShot |> Expect.equal [ ( 3, Just "Be a robot" ) ]
    , test "nothing for one that wasn't settled, or had nobody's name on it" <|
        \_ -> [ { robot | kept = Nothing }, { robot | player = Nothing } ] |> after |> List.filter (\award -> List.member award.title [ Daredevil, WorthAShot ]) |> Expect.equal []
    , test "says which dare it was" <|
        \_ ->
            List.map (Titles.deed { count = 2, other = "", word = Just "Be a robot" }) [ Daredevil, WorthAShot ]
                |> Expect.equal [ "took a dare, “Be a robot”, and kept it up", "took a dare, “Be a robot”. It didn't last" ]
    ]


suite : Test
suite =
    describe "Titles"
        [ describe "For dares" dares
        , describe "Fishbowl" fishbowlRules
        , describe "Remarks between turns" remarks
        , describe "Things" thingsRules
        , describe "Sharing them out"
            [ test "everybody gets exactly one, even in a crowd with little to go on" <|
                \_ -> Awards.fishbowl (people 14) (facts (turn 1 1 [ 5, 40 ])) |> Expect.all [ everybodyOnce 14, noRepeats ]
            , test "everybody gets one in Things too" <|
                \_ -> Awards.things (people 6) (played 2 [ [ ( 3, 1 ), ( 2, 1 ), ( 1, 4 ), ( 4, 3 ) ] ]) |> Expect.all [ everybodyOnce 6, noRepeats ]
            , test "a game nobody played has no titles" <|
                \_ -> ( Awards.fishbowl (people 4) (facts []), Awards.things (people 4) (played 1 []) ) |> Expect.equal ( [], [] )
            , test "someone who can only have one title gets it before someone with a choice" <|
                \_ ->
                    -- Both of them only got one word, but only 2 has nothing else.
                    Awards.assign (people 2)
                        [ { player = 1, title = EvilGenius, count = 1, other = Nothing, word = Nothing }
                        , { player = 2, title = EvilGenius, count = 1, other = Nothing, word = Nothing }
                        , { player = 1, title = MindReader, count = 1, other = Nothing, word = Nothing }
                        ]
                        |> List.map (\award -> ( award.player, award.title ))
                        |> List.sortBy Tuple.first
                        |> Expect.equal [ ( 1, MindReader ), ( 2, EvilGenius ) ]
            , test "nobody gets the same title twice running if there's another" <|
                \_ ->
                    Awards.assign (Dict.fromList [ ( 1, { cluesGiven = 1, shows = 0, title = Just EvilGenius } ) ])
                        [ { player = 1, title = EvilGenius, count = 1, other = Nothing, word = Nothing }
                        , { player = 1, title = MindReader, count = 1, other = Nothing, word = Nothing }
                        ]
                        |> List.map .title
                        |> Expect.equal [ MindReader ]
            , test "but they keep it if it's the only one" <|
                \_ ->
                    Awards.assign (Dict.fromList [ ( 1, { cluesGiven = 1, shows = 0, title = Just EvilGenius } ) ])
                        [ { player = 1, title = EvilGenius, count = 1, other = Nothing, word = Nothing } ]
                        |> List.map .title
                        |> Expect.equal [ EvilGenius ]
            , test "the best are saved for last" <|
                \_ ->
                    Awards.assign (people 3)
                        [ { player = 1, title = EvilGenius, count = 1, other = Nothing, word = Nothing }
                        , { player = 2, title = MostlyHarmless, count = 1, other = Nothing, word = Nothing }
                        ]
                        |> List.map .title
                        |> Expect.equal [ NoDrama, MostlyHarmless, EvilGenius ]
            , test "once goes without saying" <|
                \_ ->
                    List.map (\( title, count ) -> Titles.deed { count = count, other = "Sam", word = Nothing } title) [ ( PokerFace, 1 ), ( PokerFace, 3 ), ( Ghost, 1 ), ( Ghost, 2 ), ( KnowsTooMuch, 2 ) ]
                        |> Expect.equal
                            [ "was the last one caught"
                            , "was the last one caught, 3 times"
                            , "wrote an answer nobody could place"
                            , "wrote 2 answers nobody could place"
                            , "caught Sam twice"
                            ]
            , test "the word itself, now that the game is over" <|
                \_ ->
                    let
                        game =
                            facts [ got { by = 1, turn = 1, round = 1, word = 7, into = 58, took = 20 } ]
                    in
                    { game | words = Dict.fromList [ ( 7, { by = 2, text = "Karaoke" } ) ], wordTimes = Dict.fromList [ ( 7, 20000 ) ] }
                        |> Awards.fishbowlOptions (people 2)
                        |> List.filter (\award -> List.member award.title [ EvilGenius, BuzzerBeater, TheCloser ])
                        |> List.map (\award -> Titles.deed { count = award.count, other = "", word = award.word } award.title)
                        |> Expect.equal
                            [ "wrote “Karaoke”, which took longest: 20 seconds in all"
                            , "got “Karaoke” with 2 seconds left"
                            , "cracked “Karaoke”, which had taken 20 seconds"
                            ]
            , test "but not while people could still have to guess it" <|
                \_ ->
                    let
                        game =
                            facts (turn 1 1 [ 20, 58 ])
                    in
                    { game | words = Dict.fromList [ ( 10, { by = 2, text = "Karaoke" } ), ( 11, { by = 2, text = "Moonwalk" } ) ] }
                        |> Awards.ofTurn 1 (people 2)
                        |> Maybe.map (\award -> ( award.title, award.word ))
                        |> Expect.equal (Just ( BuzzerBeater, Nothing ))
            , test "every title has its own name" <|
                \_ -> List.map Titles.name Awards.all |> Set.fromList |> Set.size |> Expect.equal 38
            ]
        ]
