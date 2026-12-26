module GameTests exposing (suite)

import Creature
import Dict
import Expect
import Game exposing (Action(..), Clock(..), Game, Phase(..), Room, Stage(..))
import Set
import Test exposing (Test, describe, test)


host : String
host =
    "host-phone"


at : Int -> String -> Action -> Room -> Room
at now session =
    Game.apply { now = now, session = session, hostHere = True, here = [] }


lobby : Room
lobby =
    Game.newRoom { code = "ABCD", now = 1000, session = host }
        |> at 0 host (Join "Dillon" 0)
        |> at 0 "maya" (Join "Maya" 0)
        |> at 0 "sam" (Join "Sam" 0)
        |> at 0 "jo" (Join "Jo" 0)


{-| Four players, one word each: a small bowl that is easy to empty.
-}
started : Room
started =
    lobby
        |> at 0 host (SetWordsPerPlayer 1)
        |> at 0 host (SetWord 1 0 "Lighthouse")
        |> at 0 "maya" (SetWord 2 0 "Grandpa's truck")
        |> at 0 "sam" (SetWord 3 0 "Karaoke")
        |> at 0 "jo" (SetWord 4 0 "Moonwalk")
        |> at 0 host (Finalize 1)
        |> at 0 "maya" (Finalize 2)
        |> at 0 "sam" (Finalize 3)
        |> at 0 "jo" (Finalize 4)
        |> at 0 host StartGame


{-| Maya's phone gives clues, clock started at t=0.
-}
guessing : Room
guessing =
    started |> at 0 "maya" ClaimClues |> at 0 "maya" StartClock


game : Room -> Maybe Game
game room =
    case room.phase of
        Playing g ->
            Just g

        _ ->
            Nothing


bowl : Room -> List Int
bowl =
    game >> Maybe.map .bowl >> Maybe.withDefault []


current : Room -> Int
current =
    bowl >> List.head >> Maybe.withDefault -1


guess : Int -> Room -> Room
guess now room =
    at now "maya" (Guessed (current room)) room


stage : Room -> String
stage room =
    case Maybe.map .stage (game room) of
        Nothing ->
            "lobby"

        Just Between ->
            "between"

        Just (Ready _) ->
            "ready"

        Just (Guessing t) ->
            case t.clock of
                Running end ->
                    "running until " ++ String.fromInt end

                Paused left ->
                    "paused at " ++ String.fromInt left

        Just (RoundBreak t) ->
            "round break with " ++ String.fromInt (Game.remainingMs 0 t.clock)

        Just LastDare ->
            "last dare"

        Just Over ->
            "over"


player : Room -> Maybe Int
player room =
    game room |> Maybe.andThen (.stage >> Game.turnOf) |> Maybe.andThen .player


total : Room -> Int
total room =
    game room
        |> Maybe.map (\g -> Game.teamScore 0 g + Game.teamScore 1 g)
        |> Maybe.withDefault -1


round : Room -> Int
round =
    game >> Maybe.map .round >> Maybe.withDefault 0


suite : Test
suite =
    describe "Game"
        [ describe "Lobby"
            [ test "people land on alternating teams with different emblems" <|
                \_ ->
                    let
                        people =
                            Dict.values lobby.players
                    in
                    ( List.map .team people, Set.size (Set.fromList (List.map .emblem people)) )
                        |> Expect.equal ( [ 0, 1, 0, 1 ], 4 )
            , test "the same tap twice does not add the same person twice" <|
                \_ -> lobby |> at 0 "maya" (Join "Maya" 0) |> .players |> Dict.size |> Expect.equal 4
            , test "one phone can add a second person" <|
                \_ -> lobby |> at 0 "maya" (Join "Nana" 0) |> .players |> Dict.size |> Expect.equal 5
            , test "you get the creature you picked" <|
                \_ -> lobby |> at 0 "x" (Join "Ruth" 9) |> .players |> Dict.get 5 |> Maybe.map .emblem |> Expect.equal (Just 9)
            , test "the last creature in the roster can be picked" <|
                \_ -> lobby |> at 0 "x" (Join "Ruth" 19) |> .players |> Dict.get 5 |> Maybe.map .emblem |> Expect.equal (Just 19)
            , test "every creature has its own name and story" <|
                \_ ->
                    List.range 0 (Game.emblemCount - 1)
                        |> List.map (\i -> ( Creature.name i, Creature.persona i ))
                        |> Set.fromList
                        |> Set.size
                        |> Expect.equal 20
            , test "two people cannot be the same creature" <|
                \_ ->
                    lobby
                        |> at 0 "maya" (SetEmblem 2 9)
                        |> at 0 "sam" (SetEmblem 3 9)
                        |> (\r -> List.map (\id -> Dict.get id r.players |> Maybe.map .emblem) [ 2, 3 ])
                        |> Expect.equal [ Just 9, Just 2 ]
            , test "a blank name does not join" <|
                \_ -> lobby |> at 0 "x" (Join "  " 0) |> .players |> Dict.size |> Expect.equal 4
            , test "finalizing needs every word filled in" <|
                \_ ->
                    lobby
                        |> at 0 "maya" (SetWord 2 0 "Karaoke")
                        |> at 0 "maya" (Finalize 2)
                        |> .players
                        |> Dict.get 2
                        |> Maybe.map .finalized
                        |> Expect.equal (Just False)
            , test "nobody can write another phone's words" <|
                \_ ->
                    lobby
                        |> at 0 "sam" (SetWord 2 0 "Sneaky")
                        |> .players
                        |> Dict.get 2
                        |> Maybe.map (.words >> List.filter ((/=) ""))
                        |> Expect.equal (Just [])
            , test "asking for more words reopens anyone who is now short" <|
                \_ ->
                    lobby
                        |> at 0 host (SetWordsPerPlayer 1)
                        |> at 0 "maya" (SetWord 2 0 "Karaoke")
                        |> at 0 "maya" (Finalize 2)
                        |> at 0 host (SetWordsPerPlayer 2)
                        |> .players
                        |> Dict.get 2
                        |> Maybe.map .finalized
                        |> Expect.equal (Just False)
            , test "guests cannot change the setup" <|
                \_ -> lobby |> at 0 "maya" (SetWordsPerPlayer 5) |> .wordsPerPlayer |> Expect.equal 3
            , test "shuffling keeps teams even" <|
                \_ ->
                    lobby
                        |> at 0 host ShuffleTeams
                        |> .players
                        |> Dict.values
                        |> List.map .team
                        |> List.sort
                        |> Expect.equal [ 0, 0, 1, 1 ]
            , test "dropping to fewer teams moves everyone onto a team that exists" <|
                \_ ->
                    lobby
                        |> at 0 host (SetTeamCount 4)
                        |> at 0 host (MovePlayer 1 3)
                        |> at 0 host (SetTeamCount 2)
                        |> .players
                        |> Dict.values
                        |> List.all (\p -> p.team < 2)
                        |> Expect.equal True
            , test "the host can start without the stragglers, using what they wrote" <|
                \_ ->
                    lobby
                        |> at 0 "maya" (SetWord 2 0 "Karaoke")
                        |> at 0 host StartGame
                        |> bowl
                        |> List.length
                        |> Expect.equal 1
            , test "an empty bowl cannot start" <|
                \_ -> lobby |> at 0 host StartGame |> stage |> Expect.equal "lobby"
            ]
        , describe "A turn"
            [ test "any phone can give clues, even one that never joined" <|
                \_ -> started |> at 0 "tablet" ClaimClues |> at 5 "tablet" StartClock |> stage |> Expect.equal "running until 60005"
            , test "only the phone giving clues can start the clock" <|
                \_ -> started |> at 0 "maya" ClaimClues |> at 0 "sam" StartClock |> stage |> Expect.equal "ready"
            , test "a guess scores and removes the word" <|
                \_ ->
                    guess 1000 guessing
                        |> (\r -> ( List.length (bowl r), total r ))
                        |> Expect.equal ( 3, 1 )
            , test "a double tap counts once" <|
                \_ ->
                    let
                        word =
                            current guessing
                    in
                    guessing
                        |> at 1000 "maya" (Guessed word)
                        |> at 1010 "maya" (Guessed word)
                        |> total
                        |> Expect.equal 1
            , test "a skipped word comes back after every other word" <|
                \_ ->
                    let
                        word =
                            current guessing

                        after =
                            at 1000 "maya" (Skip word) guessing
                    in
                    ( current after /= word, List.reverse (bowl after) |> List.head, List.length (bowl after) )
                        |> Expect.equal ( True, Just word, 4 )
            , test "undoing a mistaken tap keeps the clock running" <|
                \_ ->
                    guess 1000 guessing
                        |> at 2000 "maya" UndoGuess
                        |> (\r -> ( stage r, total r, current r == current guessing ))
                        |> Expect.equal ( "running until 60000", 0, True )
            , test "a phone cannot undo past the start of its own turn" <|
                \_ -> at 2000 "maya" UndoGuess guessing |> stage |> Expect.equal "running until 60000"
            , test "the buzzer ends the turn and passes play to the other team" <|
                \_ ->
                    guess 1000 guessing
                        |> Game.tick 61000
                        |> (\r -> ( stage r, Maybe.map .upTeam (game r), List.length (bowl r) ))
                        |> Expect.equal ( "between", Just 1, 3 )
            , test "a tap already on its way when time runs out still counts" <|
                \_ -> Game.tick 60100 guessing |> guess 60200 |> total |> Expect.equal 1
            , test "emptying the bowl carries the time left into the next round" <|
                \_ ->
                    guessing
                        |> guess 1000
                        |> guess 2000
                        |> guess 3000
                        |> guess 20000
                        |> (\r -> ( stage r, round r, List.length (bowl r) ))
                        |> Expect.equal ( "round break with 40000", 2, 4 )
            , test "the same phone starts the next round with that time" <|
                \_ ->
                    List.foldl guess guessing [ 1000, 2000, 3000, 20000 ]
                        |> at 100000 "maya" StartClock
                        |> stage
                        |> Expect.equal "running until 140000"
            , test "all three rounds use the same words" <|
                \_ ->
                    List.foldl guess guessing [ 1000, 2000, 3000, 20000 ]
                        |> bowl
                        |> List.sort
                        |> Expect.equal (List.sort (bowl started))
            , test "the third empty bowl ends the game" <|
                \_ ->
                    List.foldl guess guessing [ 1, 2, 3, 4 ]
                        |> at 10 "maya" StartClock
                        |> (\r -> List.foldl guess r [ 11, 12, 13, 14 ])
                        |> at 20 "maya" StartClock
                        |> (\r -> List.foldl guess r [ 21, 22, 23, 24 ])
                        |> (\r -> ( stage r, total r ))
                        |> Expect.equal ( "over", 12 )
            , test "the app suggests whoever has given the fewest clues" <|
                \_ ->
                    let
                        first =
                            Game.suggestedPlayer 0 started

                        second =
                            started
                                |> at 0 "tablet" ClaimClues
                                |> at 0 "tablet" StartClock
                                |> Game.tick 61000
                                |> Game.suggestedPlayer 0
                    in
                    ( first, second ) |> Expect.equal ( Just 1, Just 3 )
            , test "anyone can choose who is up before the turn is started, from any phone" <|
                \_ -> started |> at 0 "maya" (PickClueGiver 3) |> at 0 "tablet" ClaimClues |> player |> Expect.equal (Just 3)
            , test "whoever is shown as up is who gives the clues, even from a teammate's phone" <|
                \_ -> started |> at 0 "sam" ClaimClues |> player |> Expect.equal (Just 1)
            , test "between turns, only somebody on the team that's up can be chosen" <|
                \_ -> started |> at 0 host (PickClueGiver 2) |> at 0 "tablet" ClaimClues |> player |> Expect.equal (Just 1)
            , test "backing out of a turn remembers who was chosen" <|
                \_ ->
                    started
                        |> at 0 "tablet" ClaimClues
                        |> at 0 "tablet" (PickClueGiver 3)
                        |> at 0 "tablet" ReleaseClues
                        |> at 0 "sam" ClaimClues
                        |> player
                        |> Expect.equal (Just 3)
            , test "a choice only lasts for one turn" <|
                \_ ->
                    started
                        |> at 0 host (PickClueGiver 3)
                        |> at 0 host ClaimClues
                        |> at 0 host StartClock
                        |> at 1000 host EndTurn
                        |> at 1000 host (SetUpTeam 0)
                        |> at 1000 host ClaimClues
                        |> player
                        |> Expect.equal (Just 1)
            , test "picking a person from the other team gives that team the turn" <|
                \_ ->
                    started
                        |> at 0 "tablet" ClaimClues
                        |> at 0 "tablet" (PickClueGiver 2)
                        |> at 0 "tablet" StartClock
                        |> (\r -> at 5 "tablet" (Guessed (current r)) r)
                        |> game
                        |> Maybe.map (Game.teamScore 1)
                        |> Expect.equal (Just 1)
            ]
        , describe "Getting unstuck"
            [ test "pause holds the time left, resume carries on from it" <|
                \_ ->
                    guessing
                        |> at 20000 host Pause
                        |> Game.tick 500000
                        |> at 600000 host Resume
                        |> stage
                        |> Expect.equal "running until 640000"
            , test "time can be added and removed while the clock runs" <|
                \_ -> guessing |> at 1000 host (AdjustTime 15000) |> at 1000 host (AdjustTime -5000) |> stage |> Expect.equal "running until 70000"
            , test "time can be added while paused" <|
                \_ -> guessing |> at 20000 host Pause |> at 20000 host (AdjustTime 10000) |> stage |> Expect.equal "paused at 50000"
            , test "guests cannot change the time" <|
                \_ -> guessing |> at 1000 "sam" (AdjustTime 15000) |> stage |> Expect.equal "running until 60000"
            , test "an expired turn can be reopened with fifteen seconds and the same word" <|
                \_ ->
                    let
                        reopened =
                            guess 1000 guessing |> Game.tick 61000 |> at 70000 host ReopenTurn
                    in
                    ( stage reopened, current reopened == current (guess 1000 guessing), total reopened )
                        |> Expect.equal ( "paused at 15000", True, 1 )
            , test "undoing the buzzer returns to the turn, paused" <|
                \_ -> guessing |> Game.tick 61000 |> at 70000 host Undo |> stage |> Expect.equal "paused at 10000"
            , test "undoing the last word of a round returns that word to the bowl" <|
                \_ ->
                    List.foldl guess guessing [ 1000, 2000, 3000, 20000 ]
                        |> at 21000 host Undo
                        |> (\r -> ( stage r, round r, ( List.length (bowl r), total r ) ))
                        |> Expect.equal ( "paused at 40000", 1, ( 1, 3 ) )
            , test "undoing the end of the game works too" <|
                \_ ->
                    List.foldl guess (started |> at 0 host NextRound |> at 0 host NextRound |> at 0 "maya" ClaimClues |> at 0 "maya" StartClock) [ 1, 2, 3, 4 ]
                        |> at 5 host Undo
                        |> (\r -> ( round r, List.length (bowl r) ))
                        |> Expect.equal ( 3, 1 )
            , test "points can be corrected in either direction" <|
                \_ ->
                    started
                        |> at 0 host (AdjustScore 1 1)
                        |> at 0 host (AdjustScore 1 1)
                        |> at 0 host (AdjustScore 1 -1)
                        |> game
                        |> Maybe.map (Game.teamScore 1)
                        |> Expect.equal (Just 1)
            , test "the word on screen at the buzzer can be counted" <|
                \_ -> guessing |> Game.tick 61000 |> at 62000 "maya" CountInPlay |> (\r -> ( total r, List.length (bowl r) )) |> Expect.equal ( 1, 3 )
            , test "a word that should not have counted goes back in the bowl" <|
                \_ ->
                    guess 1000 guessing
                        |> Game.tick 61000
                        |> at 62000 "maya" (TakeBack (current guessing))
                        |> (\r -> ( total r, List.length (bowl r) ))
                        |> Expect.equal ( 0, 4 )
            , test "a host can move the turn to their own phone when the clue phone dies" <|
                \_ ->
                    guessing
                        |> at 5000 host ClaimClues
                        |> (\r -> at 6000 host (Guessed (current r)) r)
                        |> total
                        |> Expect.equal 1
            , test "a guest cannot grab a turn that is running" <|
                \_ ->
                    guessing
                        |> at 5000 "sam" ClaimClues
                        |> (\r -> at 6000 "sam" (Guessed (current r)) r)
                        |> total
                        |> Expect.equal 0
            , test "a phone that claimed the turn and wandered off can be replaced by anyone" <|
                \_ -> started |> at 0 "maya" ClaimClues |> at 0 "sam" ClaimClues |> at 0 "sam" StartClock |> stage |> Expect.equal "running until 60000"
            , test "a round can be restarted without its points" <|
                \_ ->
                    guess 1000 guessing
                        |> at 2000 host RestartRound
                        |> (\r -> ( stage r, total r, List.length (bowl r) ))
                        |> Expect.equal ( "between", 0, 4 )
            , test "anyone can take over as host only when no host phone is connected" <|
                \_ ->
                    ( lobby |> at 0 "sam" BecomeHost |> Game.isHost "sam"
                    , lobby |> Game.apply { now = 0, session = "sam", hostHere = False, here = [] } BecomeHost |> Game.isHost "sam"
                    )
                        |> Expect.equal ( False, True )
            , test "somebody whose phone died mid-turn carries on giving clues on another one" <|
                \_ ->
                    started
                        |> at 0 host ClaimClues
                        |> at 0 host StartClock
                        |> at 1000 "spare" (CarryOnAs 1)
                        |> (\r -> at 2000 "spare" (Guessed (current r)) r)
                        |> total
                        |> Expect.equal 1
            , test "nobody can take over a phone that is still in the room" <|
                \_ ->
                    lobby
                        |> Game.apply { now = 0, session = "spare", hostHere = True, here = [ "maya" ] } (CarryOnAs 2)
                        |> .players
                        |> Dict.get 2
                        |> Maybe.map .session
                        |> Expect.equal (Just "maya")
            , test "a host whose phone died is still a host on another one" <|
                \_ -> lobby |> at 0 "spare" (CarryOnAs 1) |> Game.isHost "spare" |> Expect.equal True
            , test "a host can share the controls with another player" <|
                \_ -> lobby |> at 0 host (MakeHost 2) |> Game.isHost "maya" |> Expect.equal True
            , test "someone who arrives late gets a team right away" <|
                \_ -> guessing |> at 0 "late" (Join "Ruth" 0) |> .players |> Dict.get 5 |> Maybe.map .team |> Expect.equal (Just 0)
            , test "removing the person giving clues does not break the turn" <|
                \_ -> guessing |> at 0 host (RemovePlayer 1) |> guess 1000 |> total |> Expect.equal 1
            , test "playing again keeps the people and clears the words" <|
                \_ ->
                    started
                        |> at 0 host PlayAgain
                        |> (\r -> ( stage r, Dict.size r.players, Dict.values r.players |> List.any .finalized ))
                        |> Expect.equal ( "lobby", 4, False )
            , test "every stage lets the host move on" <|
                \_ ->
                    [ started, at 0 "maya" ClaimClues started, guessing, List.foldl guess guessing [ 1, 2, 3, 4 ], at 0 host Pause guessing ]
                        |> List.map (at 5 host NextRound >> stage)
                        |> Expect.equal (List.repeat 5 "between")
            ]
        ]
