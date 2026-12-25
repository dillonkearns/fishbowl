module Dares exposing (deal, forRound, mostPoints)

{-| What the other team can dare somebody to do while they give clues. Each has to
work with a phone in one hand and both eyes on it, be fine for anybody's
grandparents, and be easy for the room to hear or see going wrong.
-}

import Random exposing (Generator)
import Random.List


mostPoints : Int
mostPoints =
    3


{-| Round 1 is describing, round 2 is acting out and round 3 is one word.
-}
forRound : Int -> List String
forRound round =
    case round of
        1 ->
            [ "Use a British accent"
            , "Talk like a pirate"
            , "Whisper the whole time"
            , "Be a wildlife narrator"
            , "Say it all like bad news"
            , "Only ask questions"
            , "Never say “like”"
            , "Never say “it”"
            , "Sing every clue"
            , "Talk like a used car salesman"
            , "Talk like it's a big secret"
            , "Talk like royalty"
            , noSmiling
            ]

        2 ->
            [ "Do it all in slow motion"
            , "Stay sitting down"
            , "Don't move your feet"
            , "Keep your elbows at your sides"
            , "Only use your face"
            , "Make it a ballet"
            , "Be a robot"
            , "Be a T. rex"
            , "Act like it's very windy"
            , "Look terrified the whole time"
            , "Keep your back to your team"
            , noSmiling
            ]

        _ ->
            [ "Sing it"
            , "Whisper it"
            , "Use a British accent"
            , "Say it like it broke your heart"
            , "Say it like a wrestling announcer"
            , "Say it without moving your lips"
            , "Say it in your deepest voice"
            , "Say it in slow motion"
            , "Say it like a sleepy toddler"
            , "Say it like you've been insulted"
            , noSmiling
            ]


{-| The one where the other team gets to interfere.
-}
noSmiling : String
noSmiling =
    "No smiling. Faces will be pulled."


{-| Three to choose from. None of the last three come up again, and neither do
ones that have been taken, as long as there are enough others.
-}
deal : { round : Int, last : List String, taken : List String } -> Generator (List String)
deal { round, last, taken } =
    let
        without some =
            List.filter (\dare -> not (List.member dare some))

        rested =
            without last (forRound round)

        fresh =
            without taken rested
    in
    Random.List.shuffle
        (if List.length fresh >= 3 then
            fresh

         else
            rested
        )
        |> Random.map (List.take 3)
