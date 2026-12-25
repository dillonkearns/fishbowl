module LivelierTests exposing (suite)

{-| The parts that make a game feel like an event: awards, wins that add up over
the night, showing off, team names, who starts a round, and what each phone hears.
-}

import Awards
import Dict
import Expect
import Finale
import Game exposing (Action(..), Mode(..), Phase(..), Room, Stage(..))
import Recap
import RoomView exposing (RoomView)
import Set
import Sounds exposing (Sound(..))
import Standing
import Test exposing (Test, describe, test)
import Things
import ThingsView


host : String
host =
    "host-phone"


at : Int -> String -> Action -> Room -> Room
at now session =
    Game.apply { now = now, session = session, hostHere = True, here = [] }


{-| Dillon 1 and Sam 3 are Coral; Maya 2 and Jo 4 are Lagoon.
-}
lobby : Room
lobby =
    Game.newRoom { code = "ABCD", now = 1000, session = host }
        |> at 0 host (Join "Dillon" 0)
        |> at 0 "maya" (Join "Maya" 1)
        |> at 0 "sam" (Join "Sam" 2)
        |> at 0 "jo" (Join "Jo" 3)


written : Room
written =
    lobby
        |> at 0 host (SetWordsPerPlayer 1)
        |> at 0 host (SetWord 1 0 "Lighthouse")
        |> at 0 "maya" (SetWord 2 0 "Truck")
        |> at 0 "sam" (SetWord 3 0 "Karaoke")
        |> at 0 "jo" (SetWord 4 0 "Moonwalk")


started : Room
started =
    written |> at 0 host StartGame


begin : Int -> String -> Room -> Room
begin now session room =
    room |> at now session ClaimClues |> at now session StartClock


current : Room -> Int
current room =
    case room.phase of
        Playing game ->
            List.head game.bowl |> Maybe.withDefault -1

        _ ->
            -1


guess : Int -> String -> Room -> Room
guess now session room =
    at now session (Guessed (current room)) room


guesses : List Int -> String -> Room -> Room
guesses times session room =
    List.foldl (\now -> guess now session) room times


see : String -> Room -> RoomView
see session =
    RoomView.forPhone { now = 0, session = session, here = Set.fromList [ host, "maya", "sam", "jo" ] }


{-| Dillon gets one word, then Maya clears everything else in one turn.
-}
finished : Room
finished =
    started
        |> begin 0 host
        |> guess 5000 host
        |> at 6000 host EndTurn
        |> begin 10000 "maya"
        |> guesses [ 11000, 13000, 33000 ] "maya"
        |> at 34000 "maya" StartClock
        |> guesses [ 35000, 36000, 37000, 38000 ] "maya"
        |> at 39000 "maya" StartClock
        |> guesses [ 40000, 41000, 42000, 43000 ] "maya"


shows : Room -> List Int
shows =
    see host >> .people >> List.map .shows


gainedBy : Room -> List Int
gainedBy =
    see host >> .game >> Maybe.map (.scores >> List.map .gained) >> Maybe.withDefault []


titles : Room -> List (Maybe Awards.Title)
titles =
    see host >> .people >> List.map .title


wins : Room -> List Int
wins =
    see host >> .people >> List.map .wins


upTeam : Room -> Maybe Int
upTeam =
    see host >> .game >> Maybe.map .upTeam


heard : String -> Room -> Room -> List Sound
heard session before after =
    Sounds.between { shared = session == host } (see session before) (see session after)


{-| What is heard while somebody walks up to give clues.
-}
walksUp : Room -> Room -> List Sound
walksUp before after =
    case Recap.begins (see host before) (see host after) of
        Just recap ->
            List.range 1 400
                |> List.concatMap (\i -> Recap.sounds { from = 0, before = (i - 1) * 50, now = i * 50 } (see host after) recap)

        Nothing ->
            []


suite : Test
suite =
    describe "A livelier game"
        [ describe "Titles"
            [ test "everybody gets one, and hears about it on every phone" <|
                \_ -> see "jo" finished |> .awards |> List.map .player |> List.sort |> Expect.equal [ 1, 2, 3, 4 ]
            , test "skips are remembered" <|
                \_ ->
                    let
                        playing =
                            begin 0 host started

                        skip now room =
                            at now host (Skip (current room)) room
                    in
                    case (playing |> skip 1000 |> skip 2000 |> skip 3000).phase of
                        Playing game ->
                            Dict.get 1 game.skips |> Expect.equal (Just 3)

                        _ ->
                            Expect.fail "no game"
            , test "time added by the host isn't time played" <|
                \_ ->
                    case (begin 0 host started |> at 5000 host (AdjustTime 30000) |> guess 8000 host).phase of
                        Playing game ->
                            List.map (\s -> ( s.into, s.left )) game.solved |> Expect.equal [ ( Just 8000, Just 82000 ) ]

                        _ ->
                            Expect.fail "no game"
            , test "a turn that carries on into the next round keeps counting" <|
                \_ ->
                    case (begin 0 host started |> guesses [ 1000, 2000, 3000, 4000 ] host |> at 100000 host StartClock |> guess 102000 host).phase of
                        Playing game ->
                            List.head game.solved |> Maybe.andThen .into |> Expect.equal (Just 6000)

                        _ ->
                            Expect.fail "no game"
            , test "titles follow people into the next lobby" <|
                \_ -> finished |> at 44000 host PlayAgain |> titles |> List.filter ((==) Nothing) |> List.length |> Expect.equal 0
            , test "nobody has one before that" <|
                \_ -> titles finished |> Expect.equal [ Nothing, Nothing, Nothing, Nothing ]
            , test "a game stopped halfway leaves the old ones alone" <|
                \_ ->
                    let
                        after =
                            finished |> at 44000 host BackToLobby
                    in
                    after |> at 45000 host StartGame |> begin 46000 host |> guess 47000 host |> at 48000 host BackToLobby |> titles |> Expect.equal (titles after)
            , test "time on a skipped word counts towards it" <|
                \_ ->
                    let
                        playing =
                            begin 0 host started

                        hard =
                            current playing

                        skipped =
                            playing |> at 30000 host (Skip hard)
                    in
                    case skipped.phase of
                        Playing game ->
                            Dict.get hard game.wordTimes |> Expect.equal (Just 30000)

                        _ ->
                            Expect.fail "no game"
            , test "pausing doesn't count against a word" <|
                \_ ->
                    let
                        playing =
                            begin 0 host started

                        hard =
                            current playing

                        later =
                            playing |> at 5000 host Pause |> at 500000 host Resume |> at 502000 host (Skip hard)
                    in
                    case later.phase of
                        Playing game ->
                            Dict.get hard game.wordTimes |> Expect.equal (Just 7000)

                        _ ->
                            Expect.fail "no game"
            , test "adding time doesn't count as time spent" <|
                \_ ->
                    let
                        playing =
                            begin 0 host started

                        hard =
                            current playing

                        later =
                            playing |> at 5000 host (AdjustTime 30000) |> at 8000 host (Skip hard)
                    in
                    case later.phase of
                        Playing game ->
                            Dict.get hard game.wordTimes |> Expect.equal (Just 8000)

                        _ ->
                            Expect.fail "no game"
            , test "titles wait for the end" <|
                \_ -> see host started |> .awards |> Expect.equal []
            ]
        , describe "Wins over the night"
            [ test "everyone on the winning team gets one" <|
                \_ -> wins finished |> Expect.equal [ 0, 1, 0, 1 ]
            , test "undoing the last word takes it back" <|
                \_ -> finished |> at 44000 host Undo |> wins |> Expect.equal [ 0, 0, 0, 0 ]
            , test "they last into the next game" <|
                \_ -> finished |> at 44000 host PlayAgain |> wins |> Expect.equal [ 0, 1, 0, 1 ]
            , test "and across to Things, where the winner gets one" <|
                \_ ->
                    finished
                        |> at 44000 host (SwitchTo Things)
                        |> at 44000 host StartGame
                        |> at 44000 host (InThings (Things.AdjustPoints 1 2))
                        |> at 44000 host (InThings Things.Finish)
                        |> wins
                        |> Expect.equal [ 1, 1, 0, 1 ]
            , test "a game stopped before the end counts for nobody" <|
                \_ -> started |> begin 0 host |> guess 1000 host |> at 2000 host BackToLobby |> wins |> Expect.equal [ 0, 0, 0, 0 ]
            , test "nobody wins with no points" <|
                \_ ->
                    started
                        |> at 0 host NextRound
                        |> at 0 host NextRound
                        |> at 0 host NextRound
                        |> wins
                        |> Expect.equal [ 0, 0, 0, 0 ]
            ]
        , describe "Showing off"
            [ test "tapping your creature counts once, then rests for three seconds" <|
                \_ ->
                    lobby
                        |> at 10000 "maya" (ShowOff 2)
                        |> at 11000 "maya" (ShowOff 2)
                        |> at 13500 "maya" (ShowOff 2)
                        |> see host
                        |> .people
                        |> List.map .shows
                        |> Expect.equal [ 0, 2, 0, 0 ]
            , test "only from your own phone" <|
                \_ -> lobby |> at 10000 "maya" (ShowOff 3) |> see host |> .people |> List.map .shows |> Expect.equal [ 0, 0, 0, 0 ]
            , test "anyone can between turns" <|
                \_ -> started |> at 10000 host (ShowOff 1) |> at 10000 "maya" (ShowOff 2) |> shows |> Expect.equal [ 1, 1, 0, 0 ]
            , test "during a turn, the team that's waiting can and the team that's guessing can't" <|
                \_ ->
                    started
                        |> begin 0 host
                        |> at 10000 host (ShowOff 1)
                        |> at 10000 "sam" (ShowOff 3)
                        |> at 10000 "maya" (ShowOff 2)
                        |> at 10000 "jo" (ShowOff 4)
                        |> shows
                        |> Expect.equal [ 0, 1, 0, 1 ]
            , test "and everyone can once the game is over" <|
                \_ -> finished |> at 50000 "maya" (ShowOff 2) |> shows |> Expect.equal [ 0, 1, 0, 0 ]
            , test "a screen that was away doesn't play everybody's voice at once" <|
                \_ ->
                    heard host lobby (lobby |> at 9000 host (ShowOff 1) |> at 9000 "maya" (ShowOff 2) |> at 9000 "sam" (ShowOff 3) |> at 9000 "jo" (ShowOff 4))
                        |> List.length
                        |> Expect.equal 3
            ]
        , describe "Words got in a turn"
            [ test "count up while the turn is going" <|
                \_ -> started |> begin 0 host |> guesses [ 1000, 2000 ] host |> gainedBy |> Expect.equal [ 2, 0 ]
            , test "keep counting when the bowl fills up again" <|
                \_ ->
                    started
                        |> begin 0 host
                        |> guesses [ 1000, 2000, 3000, 4000 ] host
                        |> at 5000 host StartClock
                        |> guess 6000 host
                        |> gainedBy
                        |> Expect.equal [ 5, 0 ]
            , test "start again with the next turn" <|
                \_ -> started |> begin 0 host |> guess 1000 host |> at 2000 host EndTurn |> begin 3000 "maya" |> gainedBy |> Expect.equal [ 0, 0 ]
            ]
        , describe "Team names"
            [ test "anyone on the team can name it in the lobby" <|
                \_ -> lobby |> at 0 "maya" (RenameTeam 1 "Soggy Biscuits") |> .teamNames |> Expect.equal [ "Coral", "Soggy Biscuits" ]
            , test "but not somebody else's team" <|
                \_ -> lobby |> at 0 "maya" (RenameTeam 0 "Losers") |> .teamNames |> Expect.equal [ "Coral", "Lagoon" ]
            , test "and not mid-game" <|
                \_ -> started |> at 0 "maya" (RenameTeam 1 "Soggy Biscuits") |> .teamNames |> Expect.equal [ "Coral", "Lagoon" ]
            ]
        , describe "The team behind starts each round"
            [ test "is off to begin with: whoever empties the bowl carries on" <|
                \_ ->
                    started
                        |> begin 0 host
                        |> guesses [ 1000, 2000, 3000, 4000 ] host
                        |> see host
                        |> .game
                        |> Maybe.map
                            (\game ->
                                case game.moment of
                                    RoomView.BetweenRounds _ ->
                                        True

                                    _ ->
                                        False
                            )
                        |> Expect.equal (Just True)
            , test "when on, the turn ends with the bowl and the team behind is up" <|
                \_ ->
                    written
                        |> at 0 host (LetTeamBehindStart True)
                        |> at 0 host StartGame
                        |> begin 0 host
                        |> guess 1000 host
                        |> at 2000 host EndTurn
                        |> begin 3000 "maya"
                        |> guesses [ 4000, 5000, 6000 ] "maya"
                        |> Expect.all
                            [ upTeam >> Expect.equal (Just 0)
                            , see host >> .game >> Maybe.map (\game -> ( game.round, game.moment, game.nextTurnMs )) >> Expect.equal (Just ( 2, RoomView.BetweenTurns, 60000 ))
                            ]
            , test "a level score takes turns as usual" <|
                \_ ->
                    written
                        |> at 0 host (LetTeamBehindStart True)
                        |> at 0 host StartGame
                        |> begin 0 host
                        |> guesses [ 1000, 2000 ] host
                        |> at 2500 host EndTurn
                        |> begin 3000 "maya"
                        |> guesses [ 4000, 5000 ] "maya"
                        |> upTeam
                        |> Expect.equal (Just 0)
            , test "only a host can choose it" <|
                \_ -> lobby |> at 0 "maya" (LetTeamBehindStart True) |> .teamBehindStarts |> Expect.equal False
            ]
        , describe "The line above the scores"
            [ test "nothing before anybody scores" <|
                \_ -> Standing.headline { wordsLeft = 10, later = 40 } [ row "Coral" 0 0, row "Lagoon" 0 0 ] |> Expect.equal Nothing
            , test "how far behind" <|
                \_ -> Standing.headline { wordsLeft = 10, later = 40 } [ row "Coral" 3 1, row "Lagoon" 5 0 ] |> Expect.equal (Just "Coral is 2 behind")
            , test "a new leader" <|
                \_ -> Standing.headline { wordsLeft = 10, later = 40 } [ row "Coral" 3 0, row "Lagoon" 5 4 ] |> Expect.equal (Just "Lagoon takes the lead")
            , test "the first points aren't a comeback" <|
                \_ -> Standing.headline { wordsLeft = 10, later = 40 } [ row "Coral" 4 4, row "Lagoon" 0 0 ] |> Expect.equal (Just "Lagoon is 4 behind")
            , test "level" <|
                \_ -> Standing.headline { wordsLeft = 10, later = 40 } [ row "Coral" 4 0, row "Lagoon" 4 3 ] |> Expect.equal (Just "All level at 4")
            , test "level at the top with more teams" <|
                \_ -> Standing.headline { wordsLeft = 10, later = 40 } [ row "Coral" 4 0, row "Lagoon" 4 3, row "Kelp" 1 0 ] |> Expect.equal (Just "Coral and Lagoon are level")
            , test "a leader with more teams" <|
                \_ -> Standing.headline { wordsLeft = 10, later = 40 } [ row "Coral" 6 0, row "Lagoon" 4 3, row "Kelp" 1 0 ] |> Expect.equal (Just "Coral leads by 2")
            ]
        , describe "What the shared screen hears"
            [ test "a new arrival's creature" <|
                \_ -> heard host lobby (lobby |> at 0 "gran" (Join "Grandma" 9)) |> Expect.equal [ Voice 9 0 ]
            , test "other phones stay quiet" <|
                \_ -> heard "maya" lobby (lobby |> at 0 "gran" (Join "Grandma" 9)) |> Expect.equal []
            , test "someone showing off" <|
                \_ -> heard host lobby (lobby |> at 9000 "maya" (ShowOff 2)) |> Expect.equal [ Voice 1 0 ]
            , test "whoever is up first" <|
                \_ -> walksUp written started |> Expect.equal [ Voice 0 0 ]
            , test "a pop for each word" <|
                \_ -> heard host (begin 0 host started) (begin 0 host started |> guess 1000 host) |> Expect.equal [ Pop ]
            , test "nothing for a skip or an undo" <|
                \_ ->
                    let
                        playing =
                            begin 0 host started

                        one =
                            guess 1000 host playing
                    in
                    ( heard host playing (at 1000 host (Skip (current playing)) playing), heard host one (at 2000 host UndoGuess one) )
                        |> Expect.equal ( [], [] )
            , test "a splash when the bowl is empty" <|
                \_ ->
                    let
                        nearly =
                            begin 0 host started |> guesses [ 1000, 2000, 3000 ] host
                    in
                    heard host nearly (guess 4000 host nearly) |> Expect.equal [ Splash ]
            , test "the next person, once the buzzer is out of the way" <|
                \_ ->
                    let
                        playing =
                            begin 0 host started
                    in
                    ( heard host playing (at 2000 host EndTurn playing), walksUp playing (at 2000 host EndTurn playing) )
                        |> Expect.equal ( [], [ Voice 1 0 ] )
            , test "the finale" <|
                \_ -> heard host (finished |> at 44000 host Undo) finished |> Expect.equal [ Finale ]
            , test "a plop for each title, then the voice of whoever got it" <|
                \_ ->
                    let
                        room =
                            see host finished

                        cues =
                            List.range 0 300 |> List.concatMap (\i -> Finale.sounds { from = 0, before = i * 100, now = (i + 1) * 100 } room)
                    in
                    cues |> Expect.equal (List.concatMap (\award -> [ Pop, Voice (award.player - 1) 0 ]) room.awards)
            , test "a screen that was in the background doesn't play them all at once" <|
                \_ -> Finale.sounds { from = 0, before = 0, now = 60000 } (see host finished) |> List.length |> Expect.equal 1
            , test "nothing when nothing changed" <|
                \_ -> heard host finished finished |> Expect.equal []
            ]
        , describe "Things reveals"
            [ test "nobody but the judge sees an answer until it is guessed" <|
                \_ -> revealed "jo" reading |> Expect.equal (Just Nothing)
            , test "then every phone sees the answer, its writer and who got it" <|
                \_ ->
                    revealed "jo" (awarded (Just 3))
                        |> Expect.equal (Just (Just { text = "string", writtenBy = 1, guessedBy = 3 }))
            , test "taking the point back hides it again" <|
                \_ ->
                    awarded (Just 3)
                        |> at 0 "maya" (InThings (Things.Award cardByDillon Nothing))
                        |> revealed "jo"
                        |> Expect.equal (Just Nothing)
            , test "Things remembers the order people were caught in" <|
                \_ ->
                    case (awarded (Just 3) |> at 0 "maya" (InThings (Things.Award cardByDillon (Just 4)))).phase of
                        PlayingThings game ->
                            List.filter (\read -> read.by == 1) game.state.log |> List.map (\read -> ( read.guessedBy, read.place )) |> Expect.equal [ ( Just 4, 1 ) ]

                        _ ->
                            Expect.fail "no game"
            , test "and undo forgets it" <|
                \_ ->
                    case (awarded (Just 3) |> at 0 host Undo).phase of
                        PlayingThings game ->
                            List.map .place game.state.log |> Expect.equal [ 0, 0 ]

                        _ ->
                            Expect.fail "no game"
            , test "undo hides it too" <|
                \_ -> awarded (Just 3) |> at 0 host Undo |> revealed "jo" |> Expect.equal (Just Nothing)
            , test "the shared screen hears the writer's creature" <|
                \_ -> heard host reading (awarded (Just 3)) |> Expect.equal [ Reveal 0 ]
            , test "correcting who guessed doesn't play it twice" <|
                \_ -> heard host (awarded (Just 3)) (awarded (Just 3) |> at 0 "maya" (InThings (Things.Award cardByDillon (Just 4)))) |> Expect.equal []
            ]
        ]


row : String -> Int -> Int -> Standing.Row
row name total gained =
    { name = name, total = total, gained = gained, up = False, ledBefore = False }


reading : Room
reading =
    lobby
        |> at 0 host (ChooseMode Things)
        |> at 0 host StartGame
        |> at 0 "maya" (InThings Things.ClaimJudge)
        |> at 0 "maya" (InThings (Things.PickPrompt "Things in a drawer"))
        |> at 0 host (InThings (Things.WriteAnswer 1 "string"))
        |> at 0 "maya" (InThings (Things.WriteAnswer 2 "keys"))
        |> at 0 "maya" (InThings Things.StartReading)


cardByDillon : Int
cardByDillon =
    case reading.phase of
        PlayingThings game ->
            case game.state.stage of
                Things.Reading r ->
                    List.filter (\answer -> answer.by == 1) r.answers |> List.head |> Maybe.map .id |> Maybe.withDefault -1

                _ ->
                    -1

        _ ->
            -1


awarded : Maybe Int -> Room
awarded who =
    reading |> at 0 "maya" (InThings (Things.Award cardByDillon who))


revealed : String -> Room -> Maybe (Maybe { text : String, writtenBy : Int, guessedBy : Int })
revealed session room =
    case see session room |> .things |> Maybe.map .moment of
        Just (ThingsView.ReadingAnswers r) ->
            Just (Maybe.map (\a -> { text = a.text, writtenBy = a.writtenBy, guessedBy = a.guessedBy }) r.revealed)

        _ ->
            Nothing
