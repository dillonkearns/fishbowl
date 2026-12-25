module Depths exposing (Pair, all)

{-| Pairs of opposites for Deep Down. The top one is at the surface and the bottom
one is on the sea floor. A good pair is one people disagree about: there has to
be something to say for the middle.
-}


type alias Pair =
    { top : String, bottom : String }


all : List Pair
all =
    List.map (\( top, bottom ) -> Pair top bottom)
        [ -- Food
          ( "Snack", "Meal" )
        , ( "Finger food", "Needs a knife and fork" )
        , ( "Better cold", "Better hot" )
        , ( "Bland", "Spicy" )
        , ( "Breakfast", "Dinner" )
        , ( "Bad pizza topping", "Good pizza topping" )
        , ( "Overrated food", "Underrated food" )
        , ( "Crunchy", "Squishy" )
        , ( "Eat it every day", "Once a year is plenty" )
        , ( "Easy to cook", "Leave it to a restaurant" )
        , ( "Not a sandwich", "A sandwich" )
        , ( "Tastes bad", "Tastes good" )
        , ( "Never share it", "Made for sharing" )
        , ( "Bad with cheese", "Good with cheese" )

        -- Things
        , ( "Cheap", "Expensive" )
        , ( "Light", "Heavy" )
        , ( "Useless", "Useful" )
        , ( "Normal thing to own", "Strange thing to own" )
        , ( "Easy to lose", "Impossible to lose" )
        , ( "Bad gift", "Good gift" )
        , ( "Lasts a minute", "Lasts forever" )
        , ( "Old-fashioned", "Futuristic" )
        , ( "Soft", "Hard" )
        , ( "Fits in a pocket", "Needs a truck" )
        , ( "Buy it used", "Only buy it new" )
        , ( "Easy to draw", "Hard to draw" )
        , ( "Smells bad", "Smells good" )
        , ( "Ugly", "Beautiful" )
        , ( "Quiet", "Loud" )
        , ( "Round", "Pointy" )
        , ( "Clutter", "Decoration" )
        , ( "Would sink", "Would float" )
        , ( "Fragile", "Indestructible" )
        , ( "Throw it away", "Keep it forever" )
        , ( "One is enough", "Never too many" )

        -- Animals and nature
        , ( "Bad pet", "Good pet" )
        , ( "Harmless animal", "Dangerous animal" )
        , ( "Slow animal", "Fast animal" )
        , ( "Not very bright", "Smarter than us" )
        , ( "Would win a fight", "Would lose a fight" )
        , ( "Cute", "Terrifying" )
        , ( "Nice weather", "Stay indoors" )
        , ( "Common", "Rare" )
        , ( "Tame", "Wild" )

        -- People and jobs
        , ( "Easy job", "Hard job" )
        , ( "Boring job", "Exciting job" )
        , ( "Forgivable", "Unforgivable" )
        , ( "Bad habit", "Good habit" )
        , ( "Rude", "Polite" )
        , ( "Easy to forgive at 7", "Easy to forgive at 70" )
        , ( "Little secret", "Big secret" )
        , ( "White lie", "Whopper" )
        , ( "Tell everybody", "Tell nobody" )
        , ( "Bad advice", "Good advice" )
        , ( "Small talk", "Deep talk" )
        , ( "Bad roommate", "Good roommate" )
        , ( "Not famous", "Very famous" )
        , ( "Hero", "Villain" )
        , ( "For kids", "For grown-ups" )
        , ( "Bad superpower", "Good superpower" )
        , ( "Easy to spell", "Hard to spell" )
        , ( "Useless in an emergency", "Useful in an emergency" )
        , ( "A talent", "Just luck" )
        , ( "Do it alone", "Needs a crowd" )

        -- Doing things
        , ( "Waste of time", "Time well spent" )
        , ( "Relaxing", "Stressful" )
        , ( "Safe", "Risky" )
        , ( "Indoors", "Outdoors" )
        , ( "Not a sport", "A sport" )
        , ( "Easy to learn", "Takes a lifetime" )
        , ( "Takes a second", "Takes all day" )
        , ( "Do it in public", "Do it in private" )
        , ( "Morning thing", "Late night thing" )
        , ( "Boring", "Thrilling" )
        , ( "Chore", "Treat" )
        , ( "Bad first date", "Good first date" )
        , ( "Fun with nobody watching", "Fun with an audience" )
        , ( "Easy to quit", "Hard to quit" )
        , ( "Needs no planning", "Needs a spreadsheet" )
        , ( "Bad reason to be late", "Good reason to be late" )
        , ( "Mildly annoying", "Unbearable" )
        , ( "Barely tiring", "Exhausting" )
        , ( "Better in person", "Better on the phone" )

        -- Places and travel
        , ( "Close to home", "Far from home" )
        , ( "Bad place for a nap", "Good place for a nap" )
        , ( "Pack it", "Leave it at home" )
        , ( "Tourist trap", "Hidden gem" )
        , ( "Empty", "Crowded" )
        , ( "Bad place to live", "Good place to live" )
        , ( "Slow way to travel", "Fast way to travel" )
        , ( "Bring one", "Bring twenty" )

        -- Films, music and ideas
        , ( "Bad movie", "Good movie" )
        , ( "Happy song", "Sad song" )
        , ( "Overrated", "Underrated" )
        , ( "Guilty pleasure", "Just a pleasure" )
        , ( "Fact", "Opinion" )
        , ( "Not art", "Art" )
        , ( "Not funny", "Funny" )
        , ( "Fantasy", "Could really happen" )
        , ( "Ordinary", "Magical" )
        , ( "Fad", "Here to stay" )
        , ( "Bad invention", "Good invention" )
        , ( "Easy question", "Unanswerable question" )
        , ( "Dry", "Wet" )
        , ( "Not scary", "Very scary" )
        , ( "Straight", "Curvy" )
        , ( "Bad team name", "Good team name" )

        -- Holidays
        , ( "Naughty", "Nice" )
        , ( "Bad stocking stuffer", "Good stocking stuffer" )
        , ( "Too early to decorate", "Too late to decorate" )
        , ( "Regift it", "Treasure it" )
        , ( "Quiet holiday", "Loud holiday" )
        ]
