module DiveTests exposing (suite)

{-| Where the light is at every moment, from the click until everybody can see
who it landed on.
-}

import Dive
import Expect
import Fuzz
import Sounds exposing (Sound(..))
import Test exposing (Test, describe, fuzz, test)


suite : Test
suite =
    describe "The dive"
        [ fuzz (Fuzz.triple depth depth Fuzz.bool) "the light always ends up on whoever is hiding, and stays there" <|
            \( dive, at, up ) ->
                let
                    plan =
                        Dive.search { dive = dive, at = at, up = up }

                    gap =
                        toFloat (abs (dive - at)) * Dive.metre

                    reach =
                        Dive.track plan.reach plan.found
                in
                if abs (dive - at) <= 3 then
                    -- They are right beside the diver, so it swings round instead.
                    Expect.all [ \_ -> Dive.track plan.turn plan.found |> Expect.within (Expect.Absolute 20) -90, \_ -> plan.end |> Expect.greaterThan plan.found ] ()

                else
                    Expect.all [ \_ -> reach |> Expect.greaterThan gap, \_ -> Dive.track plan.reach (plan.end + 5000) |> Expect.within (Expect.Absolute 0.1) reach ] ()
        , fuzz (Fuzz.triple depth depth Fuzz.bool) "it is over before anybody gets bored" <|
            \( dive, at, up ) -> Dive.search { dive = dive, at = at, up = up } |> .end |> Expect.atMost 10000
        , test "the wrong way finds nobody, then turns round" <|
            \_ ->
                let
                    plan =
                        Dive.search { dive = 50, at = 40, up = False }
                in
                case plan.wrong of
                    Just { nope, again } ->
                        ( Dive.track plan.turn nope, Dive.track plan.turn again, nope < again && again < plan.found )
                            |> Expect.equal ( -180, 0, True )

                    Nothing ->
                        Expect.fail "It should have turned round"
        , test "the right way goes straight there" <|
            \_ -> Dive.search { dive = 50, at = 40, up = True } |> .wrong |> Expect.equal Nothing
        , test "each sound is heard once, however the moments fall" <|
            \_ ->
                List.range 0 200
                    |> List.concatMap (\i -> Dive.searchSounds { dive = 50, at = 40, up = False } { before = toFloat i * 50, now = toFloat (i + 1) * 50 })
                    |> Expect.equal [ Click, Nope, Click, Found { perfect = False } ]
        ]


depth : Fuzz.Fuzzer Int
depth =
    Fuzz.intRange 15 85
