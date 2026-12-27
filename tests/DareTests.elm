module DareTests exposing (suite)

import Dares
import Dict
import Expect
import Game exposing (Action(..), Game, Phase(..), Room, Stage(..))
import RoomView exposing (Moment(..), RoomView)
import Set
import Test exposing (Test, describe, test)


host : String
host =
    "host-phone"


at : Int -> String -> Action -> Room -> Room
at now session =
    Game.apply { now = now, session = session, hostHere = True, here = [] }


{-| Dillon and Sam are Coral and go first. Maya and Jo are Lagoon, so they do the
daring. Dillon is up.
-}
started : Room
started =
    Game.newRoom { code = "ABCD", now = 1000, session = host }
        |> at 0 host (Join "Dillon" 0)
        |> at 0 "maya" (Join "Maya" 0)
        |> at 0 "sam" (Join "Sam" 0)
        |> at 0 "jo" (Join "Jo" 0)
        |> at 0 host (SetWordsPerPlayer 1)
        |> writes host 1
        |> writes "maya" 2
        |> writes "sam" 3
        |> writes "jo" 4
        |> at 0 host StartGame


writes : String -> Int -> Room -> Room
writes session id room =
    room |> at 0 session (SetWord id 0 ("Word " ++ String.fromInt id)) |> at 0 session (Finalize id)


game : Room -> Maybe Game
game room =
    case room.phase of
        Playing g ->
            Just g

        _ ->
            Nothing


dealt : Room -> List String
dealt =
    game >> Maybe.map .dares >> Maybe.withDefault []


offered : Room -> Maybe Game.Offer
offered =
    game >> Maybe.andThen .offer


{-| Offers the first dare on the table.
-}
offers : String -> Int -> Room -> Room
offers session points room =
    at 0 session (OfferDare (List.head (dealt room) |> Maybe.withDefault "none") points) room


scores : Room -> List Int
scores room =
    game room |> Maybe.map (\g -> [ Game.teamScore 0 g, Game.teamScore 1 g ]) |> Maybe.withDefault []


guess : Room -> Room
guess room =
    at 1000 host (Guessed (game room |> Maybe.andThen (.bowl >> List.head) |> Maybe.withDefault -1)) room


times : Int -> (Room -> Room) -> Room -> Room
times count change room =
    List.foldl (\_ -> change) room (List.range 1 count)


{-| Dillon takes a dare for 2, gets one word, and time runs out.
-}
dared : Room
dared =
    started
        |> offers "maya" 2
        |> at 0 host ClaimClues
        |> at 0 host TakeDare
        |> guess
        |> Game.tick 61000


{-| The last bowl goes empty with a dare still to settle.
-}
daredAtTheEnd : Room
daredAtTheEnd =
    started
        |> at 0 host NextRound
        |> at 0 host NextRound
        |> offers "maya" 3
        |> at 0 host ClaimClues
        |> at 0 host TakeDare
        |> times 4 guess


stage : Room -> Maybe Stage
stage =
    game >> Maybe.map .stage


seenBy : String -> Room -> Maybe RoomView.GameView
seenBy session room =
    RoomView.forPhone { now = 0, session = session, here = Set.empty, sharedScreen = False } room |> .game


suite : Test
suite =
    describe "Dares"
        [ describe "The offer"
            [ test "is a choice of three different dares that suit the round" <|
                \_ ->
                    ( Set.size (Set.fromList (dealt started)), List.all (\dare -> List.member dare (Dares.forRound 1)) (dealt started) )
                        |> Expect.equal ( 3, True )
            , test "every round has plenty, all different and short enough to read" <|
                \_ ->
                    List.map Dares.forRound [ 1, 2, 3 ]
                        |> List.all (\dares -> List.length dares >= 8 && Set.size (Set.fromList dares) == List.length dares && List.all (\dare -> String.length dare <= 40) dares)
                        |> Expect.equal True
            , test "comes from the team that isn't up" <|
                \_ -> started |> offers "maya" 2 |> offered |> Maybe.map (\o -> ( o.points, o.from )) |> Expect.equal (Just ( 2, 1 ))
            , test "doesn't come from the team that's up" <|
                \_ -> started |> offers "sam" 2 |> offered |> Expect.equal Nothing
            , test "can be made on the shared screen, whoever's phone that is" <|
                \_ -> ( started |> offers host 2 |> offered |> Maybe.map .from, started |> offers "tablet" 2 |> offered |> Maybe.map .from ) |> Expect.equal ( Just 1, Just 1 )
            , test "can change its mind until the turn is started" <|
                \_ ->
                    started
                        |> offers "maya" 2
                        |> offers "maya" 3
                        |> at 0 host ClaimClues
                        |> offers "maya" 1
                        |> offered
                        |> Maybe.map .points
                        |> Expect.equal (Just 3)
            , test "can be taken off the table" <|
                \_ -> started |> offers "maya" 2 |> at 0 "maya" WithdrawDare |> offered |> Expect.equal Nothing
            , test "is worth 1 to 3 points" <|
                \_ -> ( started |> offers "maya" 0 |> offered, started |> offers "maya" 4 |> offered ) |> Expect.equal ( Nothing, Nothing )
            , test "has to be one of the three" <|
                \_ -> started |> at 0 "maya" (OfferDare "Leave the house" 2) |> offered |> Expect.equal Nothing
            , test "is new for each turn" <|
                \_ ->
                    let
                        next =
                            started |> at 0 host ClaimClues |> at 0 host StartClock |> Game.tick 61000
                    in
                    List.filter (\dare -> List.member dare (dealt started)) (dealt next) |> Expect.equal []
            , test "suits the new round when a round is skipped" <|
                \_ -> started |> at 0 host NextRound |> dealt |> List.all (\dare -> List.member dare (Dares.forRound 2)) |> Expect.equal True
            , test "goes away when another team is put up" <|
                \_ -> started |> offers "maya" 2 |> at 0 host (SetUpTeam 1) |> offered |> Expect.equal Nothing
            , test "can't happen with nobody to make it" <|
                \_ -> started |> at 0 host (MovePlayer 2 0) |> at 0 host (MovePlayer 4 0) |> offers host 2 |> offered |> Expect.equal Nothing
            ]
        , describe "The answer"
            [ test "taking it starts the clock" <|
                \_ ->
                    started
                        |> offers "maya" 2
                        |> at 0 host ClaimClues
                        |> at 0 host TakeDare
                        |> (\r -> ( Game.isRunning r, game r |> Maybe.map (.taken >> List.map .kept) ))
                        |> Expect.equal ( True, Just [ Nothing ] )
            , test "starting without it leaves nothing behind" <|
                \_ ->
                    started
                        |> offers "maya" 2
                        |> at 0 host ClaimClues
                        |> at 0 host StartClock
                        |> (\r -> ( Game.isRunning r, offered r, game r |> Maybe.map .taken ))
                        |> Expect.equal ( True, Nothing, Just [] )
            , test "can only come from the phone giving clues" <|
                \_ -> started |> offers "maya" 2 |> at 0 host ClaimClues |> at 0 "maya" TakeDare |> Game.isRunning |> Expect.equal False
            , test "nothing to take when nothing was offered" <|
                \_ -> started |> at 0 host ClaimClues |> at 0 host TakeDare |> Game.isRunning |> Expect.equal False
            , test "every phone sees the dare during the turn, so everybody can listen out for it" <|
                \_ ->
                    started
                        |> offers "maya" 2
                        |> at 0 host ClaimClues
                        |> at 0 host TakeDare
                        |> seenBy "jo"
                        |> Maybe.andThen .dareInPlay
                        |> Maybe.map .text
                        |> Expect.equal (List.head (dealt started))
            ]
        , describe "The verdict"
            [ test "nobody has the points until there is one" <|
                \_ -> scores dared |> Expect.equal [ 1, 0 ]
            , test "doing it pays the team that did it" <|
                \_ -> dared |> at 62000 "jo" (JudgeDare True) |> scores |> Expect.equal [ 3, 0 ]
            , test "slipping pays the team that dared them" <|
                \_ -> dared |> at 62000 "jo" (JudgeDare False) |> scores |> Expect.equal [ 1, 2 ]
            , test "shows up in what the turn was worth" <|
                \_ -> dared |> at 62000 host (JudgeDare False) |> seenBy host |> Maybe.map (.scores >> List.map .gained) |> Expect.equal (Just [ 1, 2 ])
            , test "can't be given twice" <|
                \_ -> dared |> at 62000 "jo" (JudgeDare True) |> at 62100 "jo" (JudgeDare False) |> scores |> Expect.equal [ 3, 0 ]
            , test "can't be given while they're still at it" <|
                \_ ->
                    started
                        |> offers "maya" 2
                        |> at 0 host ClaimClues
                        |> at 0 host TakeDare
                        |> at 0 "maya" (JudgeDare False)
                        |> scores
                        |> Expect.equal [ 0, 0 ]
            , test "can be undone by the host" <|
                \_ -> dared |> at 62000 "jo" (JudgeDare False) |> at 63000 host Undo |> (\r -> ( scores r, seenBy host r |> Maybe.andThen .toJudge |> Maybe.map .points )) |> Expect.equal ( [ 1, 0 ], Just 2 )
            , test "is yes if nobody says before the next turn" <|
                \_ -> dared |> at 62000 "maya" ClaimClues |> at 62000 "maya" StartClock |> scores |> Expect.equal [ 3, 0 ]
            , test "waits again if the turn is reopened" <|
                \_ ->
                    dared
                        |> at 62000 "jo" (JudgeDare False)
                        |> at 63000 host ReopenTurn
                        |> (\r -> ( scores r, seenBy host r |> Maybe.andThen .dareInPlay |> Maybe.map .points ))
                        |> Expect.equal ( [ 1, 0 ], Just 2 )
            , test "restarting the round takes the points back with the words" <|
                \_ -> dared |> at 62000 "jo" (JudgeDare True) |> at 63000 host RestartRound |> scores |> Expect.equal [ 0, 0 ]
            ]
        , describe "A dare and the bowl"
            [ test "is over once the bowl is empty, even with time left" <|
                \_ ->
                    started
                        |> offers "maya" 2
                        |> at 0 host ClaimClues
                        |> at 0 host TakeDare
                        |> times 4 guess
                        |> at 2000 host StartClock
                        |> (\r -> ( Game.isRunning r, seenBy host r |> Maybe.andThen .dareInPlay, scores r ))
                        |> Expect.equal ( True, Nothing, [ 4, 0 ] )
            , test "and is still judged after the turn" <|
                \_ ->
                    started
                        |> offers "maya" 2
                        |> at 0 host ClaimClues
                        |> at 0 host TakeDare
                        |> times 4 guess
                        |> at 2000 host StartClock
                        |> Game.tick 90000
                        |> at 91000 "maya" (JudgeDare False)
                        |> scores
                        |> Expect.equal [ 4, 2 ]
            ]
        , describe "A dare on the very last turn"
            [ test "is settled before anybody has won" <|
                \_ -> ( stage daredAtTheEnd, Game.winners daredAtTheEnd, seenBy "jo" daredAtTheEnd |> Maybe.map .moment ) |> Expect.equal ( Just LastDare, [], Just SettlingTheLastDare )
            , test "then the game is over, with the points in" <|
                \_ -> daredAtTheEnd |> at 2000 "jo" (JudgeDare False) |> (\r -> ( stage r, scores r )) |> Expect.equal ( Just Over, [ 4, 3 ] )
            , test "the host can move on without a verdict" <|
                \_ -> daredAtTheEnd |> at 2000 host NextRound |> (\r -> ( stage r, scores r )) |> Expect.equal ( Just Over, [ 7, 0 ] )
            , test "undo goes back to the question, then to the turn" <|
                \_ ->
                    let
                        asked =
                            daredAtTheEnd |> at 2000 "jo" (JudgeDare True) |> at 3000 host Undo
                    in
                    ( stage asked, at 4000 host Undo asked |> (\r -> ( scores r, Dict.get 1 r.players |> Maybe.map .cluesGiven )) )
                        |> Expect.equal ( Just LastDare, ( [ 3, 0 ], Just 0 ) )
            , test "without a dare, the game just ends" <|
                \_ ->
                    started
                        |> at 0 host NextRound
                        |> at 0 host NextRound
                        |> at 0 host ClaimClues
                        |> at 0 host StartClock
                        |> times 4 guess
                        |> stage
                        |> Expect.equal (Just Over)
            , test "the points are in the story of the game" <|
                \_ ->
                    daredAtTheEnd
                        |> at 2000 "jo" (JudgeDare False)
                        |> seenBy host
                        |> Maybe.andThen (.history >> List.reverse >> List.head)
                        |> Maybe.map .totals
                        |> Expect.equal (Just [ 4, 3 ])
            ]
        , test "a game that was going before there were dares isn't asked to pick one until its next turn ends" <|
            \_ ->
                let
                    asks room =
                        seenBy host room |> Maybe.map (.dares >> (/=) Nothing)

                    before =
                        case started.phase of
                            Playing g ->
                                { started | phase = Playing { g | dares = [] } }

                            _ ->
                                started
                in
                ( asks before
                , before |> at 0 host ClaimClues |> at 0 host StartClock |> Game.tick 61000 |> asks
                )
                    |> Expect.equal ( Just False, Just True )
        , test "ignoring dares altogether changes nothing" <|
            \_ ->
                started
                    |> at 0 host ClaimClues
                    |> at 0 host StartClock
                    |> guess
                    |> Game.tick 61000
                    |> (\r -> ( stage r, scores r, seenBy host r |> Maybe.andThen .toJudge ))
                    |> Expect.equal ( Just Between, [ 1, 0 ], Nothing )
        ]
