module Awards exposing (Award(..), for)

{-| Small honours for the end of a game of Fishbowl. They are worth nothing, and
each is a plain fact about the game, so nobody can argue with one.
-}

import Dict
import Game exposing (Game, PlayerId)
import Set


type Award
    = MindReader { players : List PlayerId, words : Int }
    | FastestFins { players : List PlayerId, words : Int }
    | BottomOfTheBowl { word : String, by : PlayerId, ms : Int }
    | QuickCatch { word : String, by : PlayerId, ms : Int }


{-| Three at most. When one person holds both clue records they get the bigger
one, which leaves room for somebody else.
-}
for : Game -> List Award
for game =
    let
        clued =
            List.filterMap (\s -> Maybe.map (\by -> ( by, s.turn )) s.by) game.solved

        most =
            best (List.map Tuple.first clued)

        fastest =
            best clued

        fastestPlayers =
            List.map Tuple.first fastest.holders |> unique

        hardest =
            Dict.toList game.wordTimes |> List.sortBy (Tuple.second >> negate) |> List.head
    in
    [ if List.length most.holders <= 2 && most.count >= 2 then
        [ MindReader { players = most.holders, words = most.count } ]

      else
        []
    , if List.length fastestPlayers <= 2 && fastest.count >= 2 && not (List.any (\id -> List.member id most.holders) fastestPlayers) then
        [ FastestFins { players = fastestPlayers, words = fastest.count } ]

      else
        []
    , hardest
        |> Maybe.andThen
            (\( id, ms ) ->
                if ms >= 1000 then
                    Maybe.map (\word -> BottomOfTheBowl { word = word.text, by = word.by, ms = ms }) (Dict.get id game.words)

                else
                    Nothing
            )
        |> toList
    , -- Only the first round, before anyone knows what's in the bowl.
      List.filter (\s -> s.round == 1) game.solved
        |> List.filterMap (\s -> Maybe.map3 (\word by ms -> { id = s.word, word = word.text, by = by, ms = ms }) (Dict.get s.word game.words) s.by s.ms)
        |> List.sortBy .ms
        |> List.head
        |> Maybe.andThen
            (\quickest ->
                if Maybe.map Tuple.first hardest == Just quickest.id || List.member quickest.by (most.holders ++ fastestPlayers) then
                    Nothing

                else
                    Just (QuickCatch { word = quickest.word, by = quickest.by, ms = quickest.ms })
            )
        |> toList
    ]
        |> List.concat
        |> List.take 3


{-| Whatever comes up most often in a list, and how often.
-}
best : List comparable -> { holders : List comparable, count : Int }
best entries =
    let
        counts =
            List.foldl (\entry -> Dict.update entry (Maybe.withDefault 0 >> (+) 1 >> Just)) Dict.empty entries

        count =
            Dict.values counts |> List.maximum |> Maybe.withDefault 0
    in
    { holders = Dict.filter (\_ n -> n == count) counts |> Dict.keys, count = count }


unique : List comparable -> List comparable
unique =
    Set.fromList >> Set.toList


toList : Maybe a -> List a
toList =
    Maybe.map List.singleton >> Maybe.withDefault []
