module FamilyNightTests exposing (suite)

import Effect.Test
import FamilyNight
import Test exposing (Test)


suite : Test
suite =
    Test.describe "Family night" (List.map Effect.Test.toTest FamilyNight.tests)
