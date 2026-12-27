module DeepTests exposing (suite)

{-| The rules of Deep Down: who may do what, what it scores, and who is told
where somebody is hiding.
-}

import Awards exposing (Title(..))
import Deep exposing (Action(..), Stage(..))
import DeepView exposing (DeepView, Moment(..))
import Depths
import Dict
import Expect
import Fuzz
import Game exposing (Action(..), Mode(..), Phase(..), Room)
import RoomView exposing (RoomView)
import Set
import Test exposing (Test, describe, fuzz, test)


host : String
host =
    "host-phone"


at : String -> Game.Action -> Room -> Room
at session =
    atTime 0 session


atTime : Int -> String -> Game.Action -> Room -> Room
atTime now session =
    Game.apply { now = now, session = session, hostHere = True, here = [] }


deep : String -> Deep.Action -> Room -> Room
deep session action =
    at session (InDeep action)


{-| People land on the smallest team, so Coral is Dillon 1 (host) and Sam 3, and
Lagoon is Maya 2 and Rosa 4. A fifth phone only watches.
-}
lobby : Room
lobby =
    Game.newRoom { code = "ABCD", now = 1000, session = host }
        |> at host (ChooseMode DeepDown)
        |> at host (Join "Dillon" 0)
        |> at "maya" (Join "Maya" 0)
        |> at "sam" (Join "Sam" 0)
        |> at "rosa" (Join "Rosa" 0)


started : Room
started =
    lobby |> at host StartGame


{-| Dillon is hiding at a depth these tests know, and has given a clue.
-}
hidAt : Int -> Room -> Room
hidAt depth room =
    case room.phase of
        PlayingDeep game ->
            let
                before =
                    game.state
            in
            { room | phase = PlayingDeep { game | state = { before | at = depth } } }

        _ ->
            room


{-| Whoever's turn it is hides on their own phone, then the clue is said.
-}
clueGiven : Int -> Room -> Room
clueGiven depth room =
    let
        phone =
            state room |> Maybe.andThen .hider |> Maybe.andThen (\id -> Dict.get id room.players) |> Maybe.map .session |> Maybe.withDefault ""
    in
    room |> deep phone ClaimHiding |> hidAt depth |> deep phone SaidIt


choosing : Room
choosing =
    started |> clueGiven 40


state : Room -> Maybe Deep.State
state room =
    case room.phase of
        PlayingDeep game ->
            Just game.state

        _ ->
            Nothing


stage : Room -> Maybe Deep.Stage
stage =
    state >> Maybe.map .stage


seen : String -> Room -> RoomView
seen session =
    RoomView.forPhone { now = 0, session = session, here = Set.fromList [ host, "maya", "sam", "rosa" ], sharedScreen = False }


see : String -> Room -> Maybe DeepView
see session =
    seen session >> .deep


totals : Room -> List Int
totals room =
    see host room |> Maybe.map (.scores >> List.map .total) |> Maybe.withDefault []


isHiding : Room -> Bool
isHiding room =
    stage room == Just Hiding


suite : Test
suite =
    describe "Deep Down"
        [ describe "Points for a dive"
            [ test "the gauge is 0 to 100, and the whole target always fits on it" <|
                \_ ->
                    ( List.map Deep.pointsFor [ 15, 16 ], ( Deep.shallowest - 15, Deep.deepest + 15 ) )
                        |> Expect.equal ( [ 2, 0 ], ( 0, 100 ) )
            , test "four within 3 m, three within 9, two within 15, and then nothing" <|
                \_ -> List.map Deep.pointsFor [ 0, 3, 4, 9, 10, 15, 16, 60 ] |> Expect.equal [ 4, 4, 3, 3, 2, 2, 0, 0 ]
            , test "too shallow by as much as too deep" <|
                \_ -> List.map Deep.pointsFor [ -3, -9, -15, -16 ] |> Expect.equal [ 4, 3, 2, 0 ]
            ]
        , describe "Getting in"
            [ test "every team with anybody on it needs two, so that somebody is left to dive" <|
                \_ ->
                    Game.newRoom { code = "ABCD", now = 1000, session = host }
                        |> at host (ChooseMode DeepDown)
                        |> at host (Join "Dillon" 0)
                        |> at "maya" (Join "Maya" 0)
                        |> at "sam" (Join "Sam" 0)
                        |> at host StartGame
                        |> .phase
                        |> Expect.equal Lobby
            , test "an empty team doesn't stop anybody" <|
                \_ -> lobby |> at host (SetTeamCount 3) |> at host StartGame |> isHiding |> Expect.equal True
            , test "every team gets a ride" <|
                \_ -> started.rides |> Dict.keys |> Expect.equal [ 0, 1 ]
            ]
        , describe "Hiding"
            [ test "the first one in hides first, and the other team gets the flashlight" <|
                \_ -> state started |> Maybe.map (\s -> ( s.hider, s.team, s.light )) |> Expect.equal (Just ( Just 1, 0, 1 ))
            , test "only the phone they are hiding on is told the words and the depth" <|
                \_ ->
                    let
                        secret session =
                            started |> deep host ClaimHiding |> see session |> Maybe.map .secret
                    in
                    ( Maybe.map (Maybe.map .at) (secret host) == Just Nothing, List.map secret [ "maya", "sam", "rosa", "tv" ] )
                        |> Expect.equal ( False, List.repeat 4 (Just Nothing) )
            , test "nobody can take the spot from a phone that has it" <|
                \_ -> started |> deep host ClaimHiding |> deep "maya" ClaimHiding |> state |> Maybe.andThen .hiderSession |> Expect.equal (Just host)
            , test "except a host, whose guest's phone has died" <|
                \_ -> started |> deep "sam" ClaimHiding |> deep host ClaimHiding |> state |> Maybe.andThen .hiderSession |> Expect.equal (Just host)
            , test "a phone that gives it up has seen it, so it changes" <|
                \_ ->
                    let
                        before =
                            started |> deep "maya" ClaimHiding
                    in
                    before
                        |> deep "maya" ReleaseHiding
                        |> Expect.all
                            [ state >> Maybe.andThen .hiderSession >> Expect.equal Nothing
                            , state >> Maybe.map .pair >> Expect.notEqual (state before |> Maybe.map .pair)
                            ]
            , test "different words are ones this room hasn't had" <|
                \_ ->
                    List.foldl (\_ ( room, had ) -> ( deep host OtherWords room, (state room |> Maybe.map (.pair >> .top) |> Maybe.withDefault "") :: had ))
                        ( deep host ClaimHiding started, [] )
                        (List.range 1 20)
                        |> Tuple.second
                        |> (\had -> Set.size (Set.fromList had))
                        |> Expect.equal 20
            , test "a teammate can hide instead, but not somebody on the other team" <|
                \_ ->
                    ( started |> deep "maya" (PickHider 3) |> state |> Maybe.andThen .hider
                    , started |> deep "maya" (PickHider 2) |> state |> Maybe.andThen .hider
                    )
                        |> Expect.equal ( Just 3, Just 1 )
            , test "a host can have anybody hide, and then their team dives" <|
                \_ ->
                    choosing
                        |> deep host (SetHider 2)
                        |> Expect.all
                            [ isHiding >> Expect.equal True
                            , state >> Maybe.map (\s -> ( s.hider, s.team, s.light )) >> Expect.equal (Just ( Just 2, 1, 0 ))
                            ]
            , test "if they leave the room somebody else on the team hides" <|
                \_ -> started |> at host (RemovePlayer 1) |> state |> Maybe.andThen .hider |> Expect.equal (Just 3)
            ]
        , describe "When people move about"
            [ test "if the last of a team leaves, the next team is up" <|
                \_ ->
                    started
                        |> at host (RemovePlayer 1)
                        |> at host (RemovePlayer 3)
                        |> state
                        |> Maybe.map (\s -> ( s.team, s.hider ))
                        |> Expect.equal (Just ( 1, Just 2 ))
            , test "whoever is about to hide has to be on the team that's up" <|
                \_ -> started |> at host (MovePlayer 1 1) |> state |> Maybe.map (\s -> ( s.team, s.hider )) |> Expect.equal (Just ( 0, Just 3 ))
            , test "nobody else can dive while the team still has a diver" <|
                \_ -> choosing |> deep "maya" (Dive 50) |> stage |> Expect.equal (stage choosing)
            , test "with no diver left anybody but the hider can" <|
                \_ ->
                    let
                        alone =
                            choosing |> at host (RemovePlayer 3)
                    in
                    List.map (\phone -> see phone alone |> Maybe.map .mayDive) [ host, "maya", "rosa" ]
                        |> Expect.equal [ Just False, Just True, Just True ]
            ]
        , describe "Choosing where to dive"
            [ test "everybody gets the words once the clue is said" <|
                \_ ->
                    [ host, "maya", "sam", "tv" ]
                        |> List.map (\session -> see session choosing |> Maybe.andThen .pair)
                        |> Expect.equal (List.repeat 4 (state choosing |> Maybe.map .pair))
            , test "but the depth still only goes to whoever is hiding" <|
                \_ ->
                    [ host, "maya", "sam", "rosa", "tv" ]
                        |> List.map (\session -> see session choosing |> Maybe.andThen .secret |> Maybe.map .at)
                        |> Expect.equal [ Just 40, Nothing, Nothing, Nothing, Nothing ]
            , test "any phone on the team can move it, and everybody sees it move" <|
                \_ -> choosing |> deep "sam" (Aim { to = 55, grabbed = True }) |> see "maya" |> Maybe.map .moment |> Expect.equal (Just (Choosing { aim = 55 }))
            , test "the other team can't, and can't dive either" <|
                \_ -> choosing |> deep "maya" (Aim { to = 55, grabbed = True }) |> deep "maya" (Dive 55) |> stage |> Expect.equal (stage choosing)
            , test "the hider's own phone isn't offered it" <|
                \_ ->
                    [ host, "maya", "sam" ]
                        |> List.map (\session -> see session choosing |> Maybe.map .mayDive)
                        |> Expect.equal [ Just False, Just False, Just True ]
            , test "a phone shared with a teammate can be passed on, and then it knows nothing" <|
                \_ ->
                    choosing
                        |> at host (Join "Gus" 3)
                        |> at host (MovePlayer 5 0)
                        |> deep host PutAway
                        |> see host
                        |> Expect.all
                            [ Maybe.map .mayDive >> Expect.equal (Just True)
                            , Maybe.andThen .secret >> Expect.equal Nothing
                            ]
            , test "it can't leave the water" <|
                \_ -> choosing |> deep "sam" (Dive 900) |> stage |> Maybe.map diveDepth |> Expect.equal (Just (Just Deep.deepest))
            , test "a host can dive for a team whose phones have died" <|
                \_ -> choosing |> deep "sam" ReleaseHiding |> deep host PutAway |> deep host (Dive 44) |> stage |> Maybe.map diveDepth |> Expect.equal (Just (Just 44))
            ]
        , describe "Pointing the flashlight"
            [ test "only the other team can" <|
                \_ ->
                    let
                        dived =
                            choosing |> deep "sam" (Dive 46)
                    in
                    ( dived |> deep "sam" (Shine True) |> stage, dived |> deep "maya" (Shine True) |> stage )
                        |> Expect.equal ( stage dived, Just Found )
            , test "the right way is worth one, whatever the dive was worth" <|
                \_ ->
                    ( choosing |> deep "sam" (Dive 46) |> deep "maya" (Shine True) |> totals
                    , choosing |> deep "sam" (Dive 70) |> deep "maya" (Shine True) |> totals
                    )
                        |> Expect.equal ( [ 3, 1 ], [ 0, 1 ] )
            , test "the wrong way is worth nothing" <|
                \_ -> choosing |> deep "sam" (Dive 46) |> deep "maya" (Shine False) |> totals |> Expect.equal [ 3, 0 ]
            , test "a perfect dive leaves nothing for the flashlight" <|
                \_ -> choosing |> deep "sam" (Dive 42) |> deep "maya" (Shine True) |> totals |> Expect.equal [ 4, 0 ]
            , fuzz (Fuzz.triple (Fuzz.intRange Deep.shallowest Deep.deepest) (Fuzz.intRange Deep.shallowest Deep.deepest) Fuzz.bool) "a clue is never worth more than four in all" <|
                \( hid, dive, up ) ->
                    started |> clueGiven hid |> deep "sam" (Dive dive) |> deep "maya" (Shine up) |> totals |> List.sum |> Expect.atMost 4
            , test "nobody is told the depth until the light is on, then everybody is" <|
                \_ ->
                    let
                        dived =
                            choosing |> deep "sam" (Dive 46)

                        found room =
                            see "tv" room |> Maybe.andThen .last |> Maybe.map .at
                    in
                    ( found dived, found (deep "maya" (Shine True) dived) ) |> Expect.equal ( Nothing, Just 40 )
            ]
        , describe "Taking turns"
            [ test "the other team dives next" <|
                \_ -> played 1 started |> state |> Maybe.map (\s -> ( s.hider, s.team, s.light )) |> Expect.equal (Just ( Just 2, 1, 0 ))
            , test "everybody on a team hides before anybody hides again" <|
                \_ -> List.range 0 4 |> List.map (\n -> played n started |> state |> Maybe.andThen .hider) |> Expect.equal [ Just 1, Just 2, Just 3, Just 4, Just 1 ]
            , test "with three teams they all take turns at both jobs" <|
                \_ ->
                    lobby
                        |> at host (SetTeamCount 3)
                        |> at "a" (Join "Ana" 4)
                        |> at "b" (Join "Ben" 5)
                        |> at host StartGame
                        |> (\room -> List.range 0 3 |> List.map (\n -> playedBy host n room |> state |> Maybe.map (\s -> ( s.team, s.light ))))
                        |> Expect.equal [ Just ( 0, 1 ), Just ( 1, 2 ), Just ( 2, 0 ), Just ( 0, 1 ) ]
            ]
        , describe "The end"
            [ test "first past the post, once everybody has seen the last dive" <|
                \_ ->
                    let
                        won =
                            lobby |> at host (SetFirstTo 4) |> at host StartGame |> clueGiven 40 |> deep "sam" (Dive 40) |> deep "maya" (Shine True)
                    in
                    ( stage won, won |> deep "maya" NextClue |> stage, won |> deep "maya" NextClue |> Game.winners )
                        |> Expect.equal ( Just Found, Just Over, [ 1, 3 ] )
            , test "a tie keeps going until somebody leads" <|
                \_ ->
                    lobby
                        |> at host (SetFirstTo 4)
                        |> at host StartGame
                        |> deep host (AdjustPoints 0 4)
                        |> deep host (AdjustPoints 1 4)
                        |> clueGiven 40
                        |> deep "sam" (Dive 40)
                        |> deep "maya" (Shine True)
                        |> deep host (AdjustPoints 1 4)
                        |> deep host NextClue
                        |> isHiding
                        |> Expect.equal True
            , test "it can be as short as four and as long as thirty" <|
                \_ -> [ 1, 12, 99 ] |> List.map (\n -> at host (SetFirstTo n) lobby |> .firstTo) |> Expect.equal [ 4, 12, 30 ]
            , test "winners keep their win, and a new game starts from nothing" <|
                \_ ->
                    started
                        |> deep host (AdjustPoints 1 3)
                        |> deep host Finish
                        |> at host PlayAgain
                        |> Expect.all
                            [ .players >> Dict.map (\_ p -> p.wins) >> Dict.values >> Expect.equal [ 0, 1, 0, 1 ]
                            , totals >> Expect.equal [ 0, 0 ]
                            ]
            ]
        , describe "The host can always sort it out"
            [ test "skip a clue, with no points for anybody" <|
                \_ -> choosing |> deep host SkipClue |> Expect.all [ isHiding >> Expect.equal True, totals >> Expect.equal [ 0, 0 ] ]
            , test "let a team dive again" <|
                \_ -> choosing |> deep "sam" (Dive 46) |> deep host DiveAgain |> see "sam" |> Maybe.map .moment |> Expect.equal (Just (Choosing { aim = 46 }))
            , test "nobody else can do any of that" <|
                \_ ->
                    let
                        dived =
                            choosing |> deep "sam" (Dive 46)
                    in
                    List.map (\action -> deep "maya" action dived |> state) [ SkipClue, DiveAgain, AdjustPoints 1 5, SetHider 2, Finish ]
                        |> Expect.equal (List.repeat 5 (state dived))
            , test "undo takes the points back too" <|
                \_ -> choosing |> deep "sam" (Dive 46) |> deep "maya" (Shine True) |> at host Undo |> Expect.all [ totals >> Expect.equal [ 0, 0 ], stage >> Maybe.map diveDepth >> Expect.equal (Just (Just 46)) ]
            , test "undo works after the end" <|
                \_ -> started |> deep host Finish |> at host Undo |> isHiding |> Expect.equal True
            ]
        , describe "Switching games"
            [ test "words written for Fishbowl are still there afterwards" <|
                \_ ->
                    lobby
                        |> at host (ChooseMode Fishbowl)
                        |> at "maya" (SetWord 2 0 "Karaoke")
                        |> at host (ChooseMode DeepDown)
                        |> at host StartGame
                        |> at host (SwitchTo Fishbowl)
                        |> Expect.all
                            [ .phase >> Expect.equal Lobby
                            , .mode >> Expect.equal Fishbowl
                            , .players >> Dict.get 2 >> Maybe.andThen (.words >> List.head) >> Expect.equal (Just "Karaoke")

                            -- Nobody has earned one yet in Fishbowl.
                            , .rides >> Expect.equal Dict.empty
                            ]
            , test "a second game brings new words" <|
                \_ ->
                    let
                        first =
                            state started |> Maybe.map (.pair >> .top) |> Maybe.withDefault ""
                    in
                    started |> at host BackToLobby |> .pairsSeen |> Set.member first |> Expect.equal True
            ]
        , describe "The words"
            [ test "there are plenty, and none twice" <|
                \_ ->
                    ( List.length Depths.all >= 100, List.length Depths.all - Set.size (Set.fromList (List.map .top Depths.all)) )
                        |> Expect.equal ( True, 0 )
            , test "they all fit on a phone" <|
                \_ -> Depths.all |> List.concatMap (\pair -> [ pair.top, pair.bottom ]) |> List.filter (\words -> String.length words > 26) |> Expect.equal []
            ]
        , describe "Titles" titles
        ]


diveDepth : Deep.Stage -> Maybe Int
diveDepth now =
    case now of
        Pointing { dive } ->
            Just dive

        _ ->
            Nothing


{-| So many clues, with a miss each time so that nobody gets anywhere.
-}
played : Int -> Room -> Room
played =
    playedBy host


playedBy : String -> Int -> Room -> Room
playedBy phone clues room =
    List.foldl (\_ -> clueGiven 15 >> deep phone (Dive 70) >> deep phone (Shine False) >> deep phone NextClue) room (List.range 1 clues)


titles : List Test
titles =
    let
        dive =
            { clue = 1, team = 0, light = 1, hider = Just 1, at = 40, dive = 60, up = True, points = 0, bonus = 1, diver = Just 3, bearer = Just 2, ms = Just 15000 }

        people =
            List.range 1 6 |> List.map (\id -> ( id, { cluesGiven = 0, shows = 0, title = Nothing } )) |> Dict.fromList

        options log =
            Awards.deepOptions people { log = log, grabs = Dict.empty }

        got title =
            List.filter (\award -> award.title == title) >> List.map (\award -> ( award.player, award.count ))
    in
    [ test "Lighthouse pointed it the right way the most, and more than once" <|
        \_ ->
            ( options [ dive ] |> got Lighthouse, options [ dive, dive, { dive | bearer = Just 4 } ] |> got Lighthouse )
                |> Expect.equal ( [], [ ( 2, 2 ) ] )
    , test "Spot on was found right away" <|
        \_ -> options [ { dive | points = 4, bonus = 0 }, dive ] |> got SpotOn |> Expect.equal [ ( 1, 1 ) ]
    , test "Cannonball only had to think for a moment" <|
        \_ -> options [ { dive | ms = Just 4200 }, dive ] |> got Cannonball |> Expect.equal [ ( 3, 4 ) ]
    , test "Deep thinker took their time" <|
        \_ -> options [ { dive | ms = Just 84000 }, dive ] |> got DeepThinker |> Expect.equal [ ( 3, 84 ) ]
    , test "Deep end hid the deepest, and Shallow end the least" <|
        \_ ->
            options [ { dive | at = 73 }, { dive | at = 16, hider = Just 5 }, dive ]
                |> Expect.all [ got DeepEnd >> Expect.equal [ ( 1, 73 ) ], got ShallowEnd >> Expect.equal [ ( 5, 16 ) ] ]
    , test "Homing pigeon landed closest" <|
        \_ -> options [ { dive | dive = 39, points = 4 }, { dive | diver = Just 6, dive = 43, points = 4 } ] |> got HomingPigeon |> Expect.equal [ ( 3, 1 ) ]
    , test "Treasure map gave the clues worth most" <|
        \_ -> options [ { dive | points = 3 }, { dive | points = 2 }, { dive | points = 4, hider = Just 5 } ] |> got TreasureMap |> Expect.equal [ ( 1, 5 ) ]
    , test "Cold feet kept moving it" <|
        \_ -> Awards.deepOptions people { log = [ dive ], grabs = Dict.fromList [ ( 3, 23 ), ( 2, 6 ) ] } |> got ColdFeet |> Expect.equal [ ( 3, 23 ) ]
    , test "everybody gets one, and a game nobody played has none" <|
        \_ ->
            ( Awards.deep people { log = [ dive ], grabs = Dict.empty } |> List.map .player |> List.sort
            , Awards.deep people { log = [], grabs = Dict.empty }
            )
                |> Expect.equal ( [ 1, 2, 3, 4, 5, 6 ], [] )
    ]
