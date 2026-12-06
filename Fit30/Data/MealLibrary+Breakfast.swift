//
//  MealLibrary+Breakfast.swift
//  Fit30
//
//  12 high-protein breakfasts (~540 kcal · ~42 g protein · ~55 g carbs · 17 g fat).
//  G6PD-safe: no fava/broad beans or legume-based ingredients.
//

import Foundation

extension MealLibrary {
    static let breakfasts: [Meal] = [
        Meal(
            id: "b_overnight_oats",
            name: "Protein Overnight Oats",
            type: .breakfast,
            summary: "Creamy oats soaked overnight with whey, chia and berries — zero morning effort.",
            protein: 42, carbs: 55, fat: 17,
            cookingMinutes: 5,
            ingredients: [
                Ingredient("Rolled oats", 55, .g, .grains),
                Ingredient("Whey protein (vanilla)", 1, .scoop, .supplements),
                Ingredient("Low-fat milk", 180, .ml, .dairyEggs),
                Ingredient("Chia seeds", 10, .g, .pantry),
                Ingredient("Mixed berries", 70, .g, .produce),
                Ingredient("Almond butter", 10, .g, .pantry)
            ],
            instructions: [
                "Add the oats, chia seeds and whey to a jar and stir to combine.",
                "Pour in the milk, stir well so no whey clumps remain.",
                "Cover and refrigerate overnight (at least 6 hours).",
                "In the morning top with berries and almond butter. Eat cold or warm for 60 seconds."
            ],
            tags: ["Meal Prep", "No-Cook", "Quick"],
            symbol: "cup.and.saucer.fill"
        ),
        Meal(
            id: "b_egg_white_omelette",
            name: "Egg-White Veggie Omelette & Toast",
            type: .breakfast,
            summary: "Fluffy egg-white omelette loaded with vegetables, avocado and wholegrain toast.",
            protein: 44, carbs: 53, fat: 17,
            cookingMinutes: 12,
            ingredients: [
                Ingredient("Liquid egg whites", 250, .ml, .dairyEggs),
                Ingredient("Whole egg", 1, .piece, .dairyEggs),
                Ingredient("Wholegrain bread", 2, .slice, .grains),
                Ingredient("Baby spinach", 40, .g, .produce),
                Ingredient("Mushrooms", 60, .g, .produce),
                Ingredient("Cherry tomatoes", 80, .g, .produce),
                Ingredient("Avocado", 40, .g, .produce),
                Ingredient("Light cheddar, grated", 15, .g, .dairyEggs),
                Ingredient("Olive oil", 1, .tsp, .pantry)
            ],
            instructions: [
                "Heat the olive oil in a non-stick pan and sauté the mushrooms and spinach for 2 minutes.",
                "Whisk the egg whites with the whole egg, a pinch of salt and pepper.",
                "Pour over the vegetables, cook on medium-low until almost set, sprinkle the cheese and fold.",
                "Toast the bread and top with sliced avocado.",
                "Serve the omelette with the toast and halved cherry tomatoes."
            ],
            tags: ["High Protein", "Vegetarian"],
            symbol: "frying.pan.fill"
        ),
        Meal(
            id: "b_khao_tom_gai",
            name: "Thai Chicken Rice Soup (Khao Tom Gai)",
            type: .breakfast,
            summary: "Comforting Thai rice soup with minced chicken, ginger and a soft egg.",
            protein: 41, carbs: 56, fat: 17,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Cooked jasmine rice", 190, .g, .grains),
                Ingredient("Chicken breast, minced", 130, .g, .protein),
                Ingredient("Whole egg", 1, .piece, .dairyEggs),
                Ingredient("Chicken stock (low sodium)", 500, .ml, .pantry),
                Ingredient("Fresh ginger, julienned", 10, .g, .produce),
                Ingredient("Garlic", 3, .clove, .produce),
                Ingredient("Rice bran oil", 2, .tsp, .pantry),
                Ingredient("Fish sauce", 1, .tsp, .spices),
                Ingredient("Spring onion & coriander", 10, .g, .produce)
            ],
            instructions: [
                "Fry the chopped garlic in the oil until golden; set the garlic oil aside.",
                "Bring the stock to a boil with the ginger. Roll the minced chicken into small balls and drop them in.",
                "Add the cooked rice and simmer 5 minutes; season with fish sauce and white pepper.",
                "Crack in the egg, turn off the heat and let it poach for 2 minutes.",
                "Serve topped with garlic oil, spring onion and coriander."
            ],
            tags: ["Thai", "Comfort", "Knee-Day Easy"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "b_protein_pancakes",
            name: "Banana Protein Pancakes",
            type: .breakfast,
            summary: "Oat-and-whey pancakes topped with Greek yogurt and a drizzle of honey.",
            protein: 43, carbs: 54, fat: 17,
            cookingMinutes: 15,
            ingredients: [
                Ingredient("Rolled oats", 45, .g, .grains),
                Ingredient("Whey protein", 1, .scoop, .supplements),
                Ingredient("Whole egg", 1, .piece, .dairyEggs),
                Ingredient("Liquid egg whites", 80, .ml, .dairyEggs),
                Ingredient("Banana", 0.5, .piece, .produce),
                Ingredient("Baking powder", 1, .tsp, .pantry),
                Ingredient("Greek yogurt (0%)", 60, .g, .dairyEggs),
                Ingredient("Honey", 1, .tsp, .pantry),
                Ingredient("Coconut oil", 1, .tsp, .pantry),
                Ingredient("Walnuts, chopped", 8, .g, .pantry)
            ],
            instructions: [
                "Blend the oats into a flour, then blend in the whey, egg, egg whites, banana and baking powder.",
                "Rest the batter for 3 minutes while a non-stick pan heats with the coconut oil.",
                "Cook small pancakes for 1–2 minutes per side until bubbles form and they turn golden.",
                "Stack and top with Greek yogurt, walnuts and honey."
            ],
            tags: ["High Protein", "Sweet Tooth"],
            symbol: "birthday.cake.fill"
        ),
        Meal(
            id: "b_greek_yogurt_bowl",
            name: "Greek Yogurt Power Bowl",
            type: .breakfast,
            summary: "Thick Greek yogurt with granola, fruit, walnuts and chia — ready in 3 minutes.",
            protein: 42, carbs: 55, fat: 17,
            cookingMinutes: 3,
            ingredients: [
                Ingredient("Greek yogurt (0%)", 250, .g, .dairyEggs),
                Ingredient("Whey protein (vanilla)", 0.5, .scoop, .supplements),
                Ingredient("Low-sugar granola", 40, .g, .grains),
                Ingredient("Strawberries", 100, .g, .produce),
                Ingredient("Banana", 0.5, .piece, .produce),
                Ingredient("Walnuts", 12, .g, .pantry),
                Ingredient("Chia seeds", 8, .g, .pantry)
            ],
            instructions: [
                "Stir the half scoop of whey into the yogurt until smooth.",
                "Spoon into a bowl and top with sliced strawberries and banana.",
                "Finish with granola, walnuts and chia seeds."
            ],
            tags: ["No-Cook", "Quick"],
            symbol: "cup.and.saucer.fill"
        ),
        Meal(
            id: "b_salmon_scramble",
            name: "Smoked Salmon Scramble on Sourdough",
            type: .breakfast,
            summary: "Soft-scrambled eggs and smoked salmon on toasted sourdough with cucumber.",
            protein: 41, carbs: 56, fat: 17,
            cookingMinutes: 10,
            ingredients: [
                Ingredient("Whole eggs", 2, .piece, .dairyEggs),
                Ingredient("Liquid egg whites", 100, .ml, .dairyEggs),
                Ingredient("Smoked salmon", 60, .g, .protein),
                Ingredient("Sourdough bread", 90, .g, .grains),
                Ingredient("Cucumber", 80, .g, .produce),
                Ingredient("Fresh dill", 2, .g, .spices),
                Ingredient("Orange", 1, .piece, .produce)
            ],
            instructions: [
                "Whisk the eggs and egg whites with black pepper.",
                "Cook in a non-stick pan over low heat, stirring gently, until just set.",
                "Toast the sourdough and pile on the eggs and smoked salmon.",
                "Garnish with dill and serve with cucumber slices and an orange."
            ],
            tags: ["Omega-3", "Quick"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "b_chicken_egg_wrap",
            name: "Chicken & Egg Breakfast Wrap",
            type: .breakfast,
            summary: "Wholewheat wrap with scrambled eggs, grilled chicken, salsa and avocado.",
            protein: 43, carbs: 54, fat: 17,
            cookingMinutes: 12,
            ingredients: [
                Ingredient("Large wholewheat tortilla", 1, .piece, .grains),
                Ingredient("Grilled chicken breast", 80, .g, .protein),
                Ingredient("Whole egg", 1, .piece, .dairyEggs),
                Ingredient("Liquid egg whites", 100, .ml, .dairyEggs),
                Ingredient("Tomato salsa", 40, .g, .pantry),
                Ingredient("Avocado", 30, .g, .produce),
                Ingredient("Light mozzarella, grated", 15, .g, .dairyEggs),
                Ingredient("Apple", 1, .piece, .produce)
            ],
            instructions: [
                "Scramble the egg and egg whites in a non-stick pan.",
                "Warm the tortilla in a dry pan for 20 seconds each side.",
                "Fill with chicken, eggs, salsa, avocado and cheese; roll tightly.",
                "Toast seam-side down for 1 minute. Serve with the apple."
            ],
            tags: ["On the Go", "Meal Prep"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "b_cottage_cheese_toast",
            name: "Cottage Cheese & Mango Toast",
            type: .breakfast,
            summary: "Rye toast piled with cottage cheese, fresh mango, almonds and a boiled egg.",
            protein: 40, carbs: 57, fat: 17,
            cookingMinutes: 8,
            ingredients: [
                Ingredient("Low-fat cottage cheese", 200, .g, .dairyEggs),
                Ingredient("Rye bread", 2, .slice, .grains),
                Ingredient("Mango", 100, .g, .produce),
                Ingredient("Whole egg, boiled", 1, .piece, .dairyEggs),
                Ingredient("Almonds, sliced", 12, .g, .pantry),
                Ingredient("Honey", 1, .tsp, .pantry),
                Ingredient("Cinnamon", 1, .tsp, .spices)
            ],
            instructions: [
                "Boil the egg for 8 minutes, cool and peel.",
                "Toast the rye bread.",
                "Spread cottage cheese over the toast and top with mango and almonds.",
                "Drizzle with honey, dust with cinnamon and serve with the egg."
            ],
            tags: ["Quick", "Vegetarian"],
            symbol: "sun.max.fill"
        ),
        Meal(
            id: "b_jok_moo",
            name: "Lean Pork Congee (Jok Moo)",
            type: .breakfast,
            summary: "Silky Thai rice congee with lean pork balls, ginger and a soft egg.",
            protein: 42, carbs: 55, fat: 17,
            cookingMinutes: 25,
            ingredients: [
                Ingredient("Jasmine rice (uncooked)", 60, .g, .grains),
                Ingredient("Lean pork mince", 130, .g, .protein),
                Ingredient("Whole egg", 1, .piece, .dairyEggs),
                Ingredient("Chicken stock (low sodium)", 700, .ml, .pantry),
                Ingredient("Fresh ginger, julienned", 10, .g, .produce),
                Ingredient("Spring onion", 10, .g, .produce),
                Ingredient("Fish sauce", 1, .tsp, .spices),
                Ingredient("Garlic oil", 1, .tsp, .pantry),
                Ingredient("White pepper", 1, .tsp, .spices)
            ],
            instructions: [
                "Rinse the rice and simmer in the stock for 20 minutes, stirring often, until it breaks down.",
                "Season the pork with pepper and fish sauce and roll into small balls.",
                "Drop the pork balls into the congee and cook 4 minutes until firm.",
                "Crack in the egg, stir gently and remove from the heat.",
                "Top with ginger, spring onion, garlic oil and white pepper."
            ],
            tags: ["Thai", "Comfort"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "b_sweet_potato_hash",
            name: "Sweet Potato & Chicken Hash with Eggs",
            type: .breakfast,
            summary: "Crispy sweet potato hash with lean chicken mince, peppers and two eggs.",
            protein: 44, carbs: 53, fat: 17,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Sweet potato, diced", 200, .g, .produce),
                Ingredient("Chicken breast, minced", 90, .g, .protein),
                Ingredient("Whole eggs", 2, .piece, .dairyEggs),
                Ingredient("Red bell pepper", 60, .g, .produce),
                Ingredient("Onion", 40, .g, .produce),
                Ingredient("Olive oil", 1, .tsp, .pantry),
                Ingredient("Smoked paprika", 1, .tsp, .spices)
            ],
            instructions: [
                "Microwave the diced sweet potato for 4 minutes to par-cook.",
                "Sauté the onion and pepper in the oil, add the chicken and cook until no longer pink.",
                "Add the sweet potato and paprika; fry until crispy at the edges.",
                "Make two wells, crack in the eggs, cover and cook until the whites are set."
            ],
            tags: ["High Protein", "Gluten-Free"],
            symbol: "frying.pan.fill"
        ),
        Meal(
            id: "b_mango_smoothie_eggs",
            name: "Mango Protein Smoothie & Boiled Eggs",
            type: .breakfast,
            summary: "Tropical mango–oat smoothie with whey, plus two boiled egg whites and one whole egg.",
            protein: 41, carbs: 56, fat: 17,
            cookingMinutes: 10,
            ingredients: [
                Ingredient("Whey protein", 1, .scoop, .supplements),
                Ingredient("Mango, frozen", 120, .g, .frozen),
                Ingredient("Rolled oats", 25, .g, .grains),
                Ingredient("Low-fat milk", 200, .ml, .dairyEggs),
                Ingredient("Greek yogurt (0%)", 50, .g, .dairyEggs),
                Ingredient("Almond butter", 10, .g, .pantry),
                Ingredient("Whole egg, boiled", 1, .piece, .dairyEggs),
                Ingredient("Egg whites, boiled", 2, .piece, .dairyEggs)
            ],
            instructions: [
                "Boil the eggs for 9 minutes, cool in cold water and peel (eat one yolk).",
                "Blend the milk, yogurt, oats, mango, whey and almond butter until smooth.",
                "Serve the smoothie cold alongside the eggs."
            ],
            tags: ["Quick", "On the Go"],
            symbol: "mug.fill"
        ),
        Meal(
            id: "b_avocado_turkey_toast",
            name: "Avocado Toast with Turkey & Eggs",
            type: .breakfast,
            summary: "Smashed avocado on wholegrain toast with sliced turkey breast and poached eggs.",
            protein: 42, carbs: 55, fat: 17,
            cookingMinutes: 10,
            ingredients: [
                Ingredient("Wholegrain bread", 2, .slice, .grains),
                Ingredient("Avocado", 35, .g, .produce),
                Ingredient("Turkey breast slices", 80, .g, .protein),
                Ingredient("Whole egg", 1, .piece, .dairyEggs),
                Ingredient("Liquid egg whites", 100, .ml, .dairyEggs),
                Ingredient("Cherry tomatoes", 80, .g, .produce),
                Ingredient("Banana", 1, .piece, .produce),
                Ingredient("Chili flakes", 1, .tsp, .spices)
            ],
            instructions: [
                "Poach the egg in simmering water for 3 minutes; cook the egg whites as a thin omelette.",
                "Toast the bread and spread with mashed avocado, salt and chili flakes.",
                "Layer the turkey, egg-white omelette and poached egg on top.",
                "Serve with cherry tomatoes and a banana."
            ],
            tags: ["High Protein", "Quick"],
            symbol: "sunrise.fill"
        )
    ]
}
