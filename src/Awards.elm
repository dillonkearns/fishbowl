module Awards exposing (Award, Title(..), all, assign, deep, deepOptions, fishbowl, fishbowlOptions, ofTurn, things, thingsOptions)

{-| A title for everybody at the end of a game. They are worth nothing, and each
is a plain fact about the game, so nobody can argue with one. A few are teasing,
but none of them says who was worst.

This knows nothing about rooms, so that the rules of every game can use it.

-}

import Dict exposing (Dict)
import Set


type alias PlayerId =
    Int


{-| `count` is the number in the sentence: words, seconds or times, depending on
the title. `other` is somebody else it is about, and `word` the word, the dare or
the answer it is about, which is only for the end of a game: Fishbowl is a memory game.
-}
type alias Award =
    { player : PlayerId, title : Title, count : Int, other : Maybe PlayerId, word : Maybe String }


type Title
    = -- Fishbowl
      EvilGenius
    | SlowBurn
    | BuzzerBeater
    | PickyEater
    | OnARoll
    | TheCloser
    | QuickCatch
    | FastestFins
    | MindReader
    | SoftTouch
    | LikeClockwork
    | CleanPlate
    | MostlyHarmless
    | SecretWeapon
    | Daredevil
    | WorthAShot
      -- Things
    | PokerFace
    | Ghost
    | KnowsTooMuch
    | OpenBook
    | HouseholdName
    | QuickDraw
    | WideNet
    | Bloodhound
    | FashionablyLate
    | HereComesTheJudge
    | HereForTheSnacks
      -- Deep Down
    | Lighthouse
    | SpotOn
    | HomingPigeon
    | TreasureMap
    | Cannonball
    | DeepThinker
    | DeepEnd
    | ShallowEnd
    | ColdFeet
      -- All of them
    | ShowPony
    | NoDrama


{-| The best ones first. When somebody could have several they get the first of
these, and when they are given out it goes the other way, to end on a good one.
-}
all : List Title
all =
    [ EvilGenius
    , Daredevil
    , SlowBurn
    , PokerFace
    , WorthAShot
    , SpotOn
    , BuzzerBeater
    , KnowsTooMuch
    , Ghost
    , PickyEater
    , OnARoll
    , OpenBook
    , HomingPigeon
    , Lighthouse
    , TreasureMap
    , TheCloser
    , HouseholdName
    , QuickCatch
    , FastestFins
    , QuickDraw
    , WideNet
    , MindReader
    , Bloodhound
    , Cannonball
    , DeepThinker
    , ColdFeet
    , DeepEnd
    , ShallowEnd
    , SoftTouch
    , LikeClockwork
    , FashionablyLate
    , MostlyHarmless
    , HereForTheSnacks
    , SecretWeapon
    , HereComesTheJudge
    , CleanPlate
    , ShowPony
    , NoDrama
    ]


rank : Title -> Int
rank title =
    List.indexedMap Tuple.pair all
        |> List.filter (\( _, one ) -> one == title)
        |> List.head
        |> Maybe.map Tuple.first
        |> Maybe.withDefault (List.length all)


type alias People p =
    Dict PlayerId { p | cluesGiven : Int, shows : Int, title : Maybe Title }


type alias Fishbowl g s w d =
    { g
        | solved : List { s | word : Int, round : Int, turn : Int, by : Maybe PlayerId, ms : Maybe Int, into : Maybe Int, left : Maybe Int }
        , words : Dict Int { w | by : PlayerId, text : String }
        , wordTimes : Dict Int Int
        , skips : Dict PlayerId Int
        , taken : List { d | dare : String, points : Int, player : Maybe PlayerId, kept : Maybe Bool }
    }


type alias Things s r =
    { s | round : Int, judged : Dict PlayerId Int, log : List { r | round : Int, by : PlayerId, guessedBy : Maybe PlayerId, place : Int, text : Maybe String, judge : Bool } }


{-| Everybody's title at the end of a game of Fishbowl, in the order to give
them out. There are none if nothing happened.
-}
fishbowl : People p -> Fishbowl g s w d -> List Award
fishbowl people game =
    if List.isEmpty game.solved then
        []

    else
        assign people (fishbowlOptions people game)


{-| The most remarkable thing about one turn, for the shared screen to mention
before the next one. Most turns aren't, and then it says nothing.
-}
ofTurn : Int -> People p -> Fishbowl g s w d -> Maybe Award
ofTurn turn people game =
    let
        during =
            List.filter (\s -> s.turn == turn) game.solved

        turnSizes =
            List.filterMap (\s -> Maybe.map (always s.turn) s.by) game.solved |> tally

        -- Being best so far means nothing until somebody else has had a go.
        record =
            Dict.remove turn turnSizes
                |> Dict.values
                |> List.maximum
                |> Maybe.map (\before -> List.length during > before)
                |> Maybe.withDefault False

        worthSaying award =
            List.member award.title [ SlowBurn, BuzzerBeater, OnARoll, TheCloser ] || (award.title == FastestFins && record)
    in
    fishbowlOptions people { game | solved = during }
        |> List.filter worthSaying
        |> List.sortBy (.title >> rank)
        |> List.head
        |> Maybe.map (\award -> { award | word = Nothing })


things : People p -> Things s r -> List Award
things people game =
    if List.all (\read -> read.guessedBy == Nothing) game.log then
        []

    else
        assign people (thingsOptions people game)


type alias Deep s d =
    { s
        | log : List { d | hider : Maybe PlayerId, at : Int, dive : Int, points : Int, bonus : Int, diver : Maybe PlayerId, bearer : Maybe PlayerId, ms : Maybe Int }
        , grabs : Dict PlayerId Int
    }


deep : People p -> Deep s d -> List Award
deep people game =
    if List.isEmpty game.log then
        []

    else
        assign people (deepOptions people game)



-- SHARING THEM OUT


{-| One each, and no title twice, apart from the one for people with nothing
else. Whoever has the fewest to choose from goes first.
-}
assign : People p -> List Award -> List Award
assign people options =
    let
        fresh id award =
            (Dict.get id people |> Maybe.andThen .title) /= Just award.title

        share waiting left given =
            let
                choices id =
                    List.filter (\award -> award.player == id) left

                next =
                    List.map (\id -> ( id, choices id )) waiting
                        |> List.sortBy (\( id, mine ) -> ( List.length mine, id ))
                        |> List.filter (\( _, mine ) -> not (List.isEmpty mine))
                        |> List.head
            in
            case next of
                Just ( id, mine ) ->
                    let
                        best =
                            List.sortBy (.title >> rank)
                                (if List.any (fresh id) mine then
                                    List.filter (fresh id) mine

                                 else
                                    mine
                                )
                                |> List.head
                    in
                    case best of
                        Just award ->
                            share (List.filter ((/=) id) waiting) (List.filter (\other -> other.title /= award.title) left) (award :: given)

                        Nothing ->
                            given

                Nothing ->
                    List.map (\id -> { player = id, title = NoDrama, count = 0, other = Nothing, word = Nothing }) waiting ++ given
    in
    share (Dict.keys people) options []
        |> List.sortBy (\award -> ( -(rank award.title), award.player ))



-- FISHBOWL


{-| Every title anybody has earned. Two people can have earned the same one.
-}
fishbowlOptions : People p -> Fishbowl g s w d -> List Award
fishbowlOptions people game =
    let
        solves =
            List.filterMap
                (\s -> Maybe.map (\by -> { by = by, turn = s.turn, word = s.word, round = s.round, ms = s.ms, into = s.into, left = s.left }) s.by)
                game.solved

        wordsBy =
            tally (List.map .by solves)

        words id =
            Dict.get id wordsBy |> Maybe.withDefault 0

        turns =
            List.map (\s -> ( s.by, s.turn )) solves |> tally |> Dict.toList

        intoTurn ( by, turn ) =
            List.filter (\s -> s.by == by && s.turn == turn) solves |> List.filterMap .into |> List.sort

        gaveClues =
            Dict.filter (\_ person -> person.cluesGiven > 0) people |> Dict.keys

        brandNew =
            List.filter (\s -> s.round == 1) solves |> List.filterMap (\s -> Maybe.map (\ms -> { by = s.by, ms = ms, word = s.word }) s.ms)

        hardest =
            Dict.values game.wordTimes |> List.maximum |> Maybe.withDefault 0

        wordTimesByWriter =
            Dict.toList game.wordTimes
                |> List.filterMap (\( word, ms ) -> Dict.get word game.words |> Maybe.map (\written -> { by = written.by, ms = ms, word = word }))

        -- For whoever's dare was worth the most.
        daring title kept =
            let
                theirs =
                    List.filterMap
                        (\dare ->
                            if dare.kept == Just kept then
                                Maybe.map (\id -> { id = id, points = dare.points, text = dare.dare }) dare.player

                            else
                                Nothing
                        )
                        game.taken
            in
            List.map (\dare -> ( dare.id, dare.points )) theirs
                |> most
                |> give title identity
                |> List.map
                    (\award ->
                        { award
                            | word =
                                List.filter (\dare -> dare.id == award.player && dare.points == award.count) theirs
                                    |> List.head
                                    |> Maybe.map .text
                        }
                    )

        about title holders entries =
            List.map (\entry -> ( entry.by, entry.ms )) entries |> holders |> give title seconds |> List.map (naming entries)

        -- Counts are rounded, so look for the time that made them.
        naming entries award =
            { award
                | word =
                    List.filter (\entry -> entry.by == award.player && seconds entry.ms == award.count) entries
                        |> List.head
                        |> Maybe.andThen (\entry -> Dict.get entry.word game.words)
                        |> Maybe.map .text
            }
    in
    List.concat
        [ wordTimesByWriter |> List.filter (\entry -> entry.ms >= 5000) |> about EvilGenius most
        , wordTimesByWriter |> List.filter (\entry -> entry.ms * 2 < hardest) |> about SoftTouch least
        , List.filterMap
            (\( key, _ ) ->
                case intoTurn key of
                    first :: rest ->
                        if first >= 40000 && List.length rest >= 2 then
                            Just ( Tuple.first key, first )

                        else
                            Nothing

                    [] ->
                        Nothing
            )
            turns
            |> most
            |> give SlowBurn seconds
        , List.filterMap (\s -> Maybe.map (\left -> { by = s.by, ms = left, word = s.word }) s.left) solves |> List.filter (\entry -> entry.ms <= 3000) |> about BuzzerBeater least
        , Dict.toList game.skips |> List.filter (\( _, skips ) -> skips >= 2) |> most |> give PickyEater identity
        , List.concatMap
            (\( key, _ ) ->
                let
                    times =
                        intoTurn key
                in
                List.map2 (\from to -> ( Tuple.first key, to - from )) times (List.drop 2 times)
            )
            turns
            |> List.filter (\( _, ms ) -> ms <= 12000)
            |> least
            |> give OnARoll seconds
        , brandNew |> List.filter (\entry -> entry.ms >= 15000) |> about TheCloser most
        , brandNew |> List.filter (\entry -> entry.ms <= 10000) |> about QuickCatch least
        , List.map (\( ( by, _ ), count ) -> ( by, count )) turns |> List.filter (\( _, count ) -> count >= 3) |> most |> give FastestFins identity
        , Dict.toList wordsBy |> List.filter (\( _, count ) -> count >= 2) |> most |> give MindReader identity
        , Dict.toList people
            |> List.filterMap
                (\( id, person ) ->
                    case List.filter (\( ( by, _ ), _ ) -> by == id) turns |> List.map Tuple.second of
                        first :: rest ->
                            if List.length rest >= 1 && List.length rest + 1 == person.cluesGiven && List.all ((==) first) rest then
                                Just ( id, first )

                            else
                                Nothing

                        [] ->
                            Nothing
                )
            |> give LikeClockwork identity
        , List.filter (\id -> words id >= 4 && not (Dict.member id game.skips)) gaveClues |> List.map (\id -> ( id, words id )) |> give CleanPlate identity
        , List.map (\id -> ( id, words id )) gaveClues
            |> least
            |> List.filter (\( _, count ) -> count <= 2 && count < (Dict.values wordsBy |> List.maximum |> Maybe.withDefault 0))
            |> give MostlyHarmless identity
        , Dict.toList people |> List.filter (\( id, person ) -> person.cluesGiven == 0 && words id == 0) |> List.map (\( id, _ ) -> ( id, 0 )) |> give SecretWeapon identity
        , daring Daredevil True
        , daring WorthAShot False
        , showPony people
        ]



-- THINGS


thingsOptions : People p -> Things s r -> List Award
thingsOptions people game =
    let
        -- Naming the writer as the one who guessed is only ever a slip.
        caught =
            List.filterMap
                (\read -> Maybe.map (\by -> { by = by, writer = read.by, round = read.round, place = read.place, text = read.text }) read.guessedBy)
                game.log
                |> List.filter (\guess -> guess.by /= guess.writer)

        rounds =
            List.map .round game.log |> Set.fromList |> Set.toList

        inRound round =
            List.filter (\guess -> guess.round == round) caught |> List.sortBy .place

        firsts =
            List.map inRound rounds |> List.filter (\inOrder -> List.length inOrder >= 2) |> List.filterMap List.head

        -- Nobody can guess the judge, and whoever is left at the end has only
        -- their own answer to guess. So one more can be out there at most.
        finished round =
            List.length (List.filter (\read -> read.round == round && read.guessedBy == Nothing && not read.judge) game.log) <= 1

        -- Being left until last only counts if everybody else was caught.
        lasts =
            List.filter finished rounds
                |> List.map inRound
                |> List.filter (\inOrder -> List.length inOrder >= 2)
                |> List.filterMap (List.reverse >> List.head)

        -- The host can stop halfway through reading, which isn't the same as
        -- nobody working it out.
        ghosts =
            List.filter (\read -> read.guessedBy == Nothing && not read.judge && (read.round < game.round || finished read.round) && not (List.isEmpty (inRound read.round))) game.log

        guesses id =
            List.filter (\guess -> guess.by == id) caught |> List.length

        times =
            tally >> Dict.toList

        answered =
            tally (List.map .by game.log)

        -- One of these answers that has to do with whoever got the title. They
        -- have all been guessed, so quoting one gives nothing away. Titles for
        -- writing quote the latest and titles for guessing the first, so that
        -- the same answer doesn't keep coming up.
        quoting which involves guesses_ =
            List.map
                (\award ->
                    { award
                        | word =
                            List.filter (involves award) guesses_
                                |> List.sortBy (\guess -> ( which guess.round, which guess.place ))
                                |> List.head
                                |> Maybe.andThen .text
                    }
                )

        wrote award guess =
            guess.writer == award.player

        guessed award guess =
            guess.by == award.player

        different =
            Set.fromList >> Set.toList >> List.map Tuple.first >> times
    in
    List.concat
        [ List.map .writer lasts |> times |> most |> give PokerFace identity |> quoting negate wrote lasts
        , List.map .writer firsts |> times |> most |> give OpenBook identity |> quoting negate wrote firsts
        , List.map .by ghosts |> times |> most |> give Ghost identity
        , List.map .by firsts |> times |> most |> give QuickDraw identity |> quoting identity guessed firsts
        , List.map .by caught |> times |> List.filter (\( _, count ) -> count >= 2) |> most |> give Bloodhound identity |> quoting identity guessed caught
        , List.map (\guess -> ( guess.by, guess.writer )) caught
            |> times
            |> List.filter (\( _, count ) -> count >= 2)
            |> List.sortBy (Tuple.second >> negate)
            |> List.map (\( ( by, writer ), count ) -> { player = by, title = KnowsTooMuch, count = count, other = Just writer, word = Nothing })
            |> quoting identity (\award guess -> guessed award guess && Just guess.writer == award.other) caught
        , List.map (\guess -> ( guess.by, guess.writer )) caught |> different |> List.filter (\( _, count ) -> count >= 3) |> most |> give WideNet identity
        , List.map (\guess -> ( guess.writer, guess.by )) caught |> different |> List.filter (\( _, count ) -> count >= 2) |> most |> give HouseholdName identity
        , Dict.keys people
            |> List.map (\id -> ( id, List.length rounds - (Dict.get id answered |> Maybe.withDefault 0) ))
            |> List.filter (\( _, missed ) -> missed >= 1)
            |> most
            |> give FashionablyLate identity
        , Dict.toList game.judged |> List.filter (\( _, count ) -> count >= 2) |> most |> give HereComesTheJudge identity
        , Dict.keys people |> List.filter (\id -> guesses id == 0) |> List.map (\id -> ( id, 0 )) |> give HereForTheSnacks identity
        , showPony people
        ]



-- DEEP DOWN


deepOptions : People p -> Deep s d -> List Award
deepOptions people game =
    let
        -- Somebody who has left since doesn't get a title.
        by who what =
            List.filterMap
                (\dive ->
                    who dive
                        |> Maybe.andThen
                            (\id ->
                                if Dict.member id people then
                                    Maybe.map (Tuple.pair id) (what dive)

                                else
                                    Nothing
                            )
                )
                game.log

        sums =
            List.foldl (\( id, amount ) -> Dict.update id (Maybe.withDefault 0 >> (+) amount >> Just)) Dict.empty >> Dict.toList
    in
    List.concat
        [ by .hider (.points >> Just) |> List.filter (\( _, points ) -> points == 4) |> List.map Tuple.first |> tally |> Dict.toList |> most |> give SpotOn identity
        , by .bearer (.bonus >> Just) |> sums |> List.filter (\( _, right ) -> right >= 2) |> most |> give Lighthouse identity
        , by .diver (\dive -> Just (abs (dive.dive - dive.at))) |> List.filter (\( _, miss ) -> miss <= 3) |> least |> give HomingPigeon identity
        , by .hider (.points >> Just) |> sums |> List.filter (\( _, points ) -> points >= 3) |> most |> give TreasureMap identity
        , by .diver .ms |> List.filter (\( _, ms ) -> ms <= 10000) |> least |> give Cannonball seconds
        , by .diver .ms |> List.filter (\( _, ms ) -> ms >= 30000) |> most |> give DeepThinker seconds
        , by .hider (.at >> Just) |> List.filter (\( _, at ) -> at >= 70) |> most |> give DeepEnd identity
        , by .hider (.at >> Just) |> List.filter (\( _, at ) -> at <= 30) |> least |> give ShallowEnd identity
        , Dict.toList game.grabs |> List.filter (\( id, grabs ) -> grabs >= 5 && Dict.member id people) |> most |> give ColdFeet identity
        , showPony people
        ]



-- COUNTING


showPony : People p -> List Award
showPony people =
    Dict.toList people |> List.map (\( id, person ) -> ( id, person.shows )) |> List.filter (\( _, shows ) -> shows >= 3) |> most |> give ShowPony identity


give : Title -> (Int -> Int) -> List ( PlayerId, Int ) -> List Award
give title count holders =
    List.map (\( id, amount ) -> { player = id, title = title, count = count amount, other = Nothing, word = Nothing }) holders


{-| Whoever has the biggest number, or all of them when it's a tie.
-}
most : List ( PlayerId, Int ) -> List ( PlayerId, Int )
most entries =
    let
        best =
            List.map Tuple.second entries |> List.maximum
    in
    List.filter (\( _, amount ) -> Just amount == best) entries |> Set.fromList |> Set.toList


least : List ( PlayerId, Int ) -> List ( PlayerId, Int )
least =
    List.map (Tuple.mapSecond negate) >> most >> List.map (Tuple.mapSecond negate)


tally : List comparable -> Dict comparable Int
tally =
    List.foldl (\entry -> Dict.update entry (Maybe.withDefault 0 >> (+) 1 >> Just)) Dict.empty


seconds : Int -> Int
seconds ms =
    max 1 (round (toFloat ms / 1000))
