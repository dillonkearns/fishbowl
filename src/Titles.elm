module Titles exposing (deed, name, remark)

{-| What each title is called, and the sentence that explains it. A sentence
follows somebody's name, and never gives away a word or an answer.
-}

import Awards exposing (Title(..))


name : Title -> String
name title =
    case title of
        EvilGenius ->
            "Evil genius"

        SlowBurn ->
            "Slow burn"

        BuzzerBeater ->
            "Buzzer beater"

        PickyEater ->
            "Picky eater"

        OnARoll ->
            "On a roll"

        TheCloser ->
            "The closer"

        QuickCatch ->
            "Quick catch"

        FastestFins ->
            "Fastest fins"

        MindReader ->
            "Mind reader"

        SoftTouch ->
            "Soft touch"

        LikeClockwork ->
            "Like clockwork"

        CleanPlate ->
            "Clean plate"

        MostlyHarmless ->
            "Mostly harmless"

        SecretWeapon ->
            "Secret weapon"

        PokerFace ->
            "Poker face"

        Ghost ->
            "Ghost"

        KnowsTooMuch ->
            "Knows too much"

        OpenBook ->
            "Open book"

        HouseholdName ->
            "Household name"

        QuickDraw ->
            "Quick draw"

        WideNet ->
            "Wide net"

        Bloodhound ->
            "Bloodhound"

        FashionablyLate ->
            "Fashionably late"

        HereComesTheJudge ->
            "Here comes the judge"

        HereForTheSnacks ->
            "Here for the snacks"

        ShowPony ->
            "Show pony"

        NoDrama ->
            "No drama"


{-| `other` is the name of anybody else it mentions.
-}
deed : { count : Int, other : String } -> Title -> String
deed { count, other } title =
    let
        plural one many =
            String.fromInt count
                ++ " "
                ++ (if count == 1 then
                        one

                    else
                        many
                   )

        seconds =
            plural "second" "seconds"

        words =
            plural "word" "words"

        times =
            case count of
                1 ->
                    ""

                2 ->
                    " twice"

                _ ->
                    " " ++ String.fromInt count ++ " times"

        -- After a sentence that is already complete.
        andAgain =
            if count > 1 then
                "," ++ times

            else
                ""
    in
    case title of
        EvilGenius ->
            "wrote the word that took longest: " ++ seconds ++ " in all"

        SlowBurn ->
            "got nothing for " ++ seconds ++ ", then couldn't miss"

        BuzzerBeater ->
            "got a word with " ++ seconds ++ " left"

        PickyEater ->
            "skipped " ++ words

        OnARoll ->
            "got 3 words in " ++ seconds

        TheCloser ->
            "cracked a word that had taken " ++ seconds

        QuickCatch ->
            "got a brand new word in " ++ seconds

        FastestFins ->
            "got " ++ words ++ " in one turn"

        MindReader ->
            "got " ++ words ++ " across"

        SoftTouch ->
            "wrote the easiest word: " ++ seconds ++ " in all"

        LikeClockwork ->
            "got exactly " ++ words ++ " every single turn"

        CleanPlate ->
            "never skipped a word"

        MostlyHarmless ->
            if count == 0 then
                "gave clues, and nobody got hurt"

            else
                "got " ++ words ++ ", and nobody got hurt"

        SecretWeapon ->
            "never gave a clue, and never said why"

        PokerFace ->
            "was the last one caught" ++ andAgain

        Ghost ->
            if count == 1 then
                "wrote an answer nobody could place"

            else
                "wrote " ++ String.fromInt count ++ " answers nobody could place"

        KnowsTooMuch ->
            "caught " ++ other ++ times

        OpenBook ->
            "was the first one caught" ++ andAgain

        HouseholdName ->
            "was caught by " ++ String.fromInt count ++ " different people"

        QuickDraw ->
            "got the first guess of the round" ++ andAgain

        WideNet ->
            "caught " ++ String.fromInt count ++ " different people"

        Bloodhound ->
            "sniffed out " ++ plural "answer" "answers"

        FashionablyLate ->
            "missed " ++ plural "prompt" "prompts"

        HereComesTheJudge ->
            "judged " ++ plural "prompt" "prompts"

        HereForTheSnacks ->
            "didn't guess a single answer, and had a lovely time"

        ShowPony ->
            "made their creature show off" ++ times

        NoDrama ->
            "turned up, joined in and caused no trouble"


{-| What to say about a turn that has just ended, under how many words it got.
Only the titles from `Awards.ofTurn` have one.
-}
remark : { count : Int } -> Title -> String
remark { count } title =
    let
        seconds =
            String.fromInt count
                ++ (if count == 1 then
                        " second"

                    else
                        " seconds"
                   )
    in
    case title of
        SlowBurn ->
            "Nothing for " ++ seconds ++ ", then couldn't miss"

        BuzzerBeater ->
            "One with " ++ seconds ++ " left"

        OnARoll ->
            "3 of them in " ++ seconds

        TheCloser ->
            "Cracked one that had taken " ++ seconds

        FastestFins ->
            "The most in one turn so far"

        _ ->
            ""
