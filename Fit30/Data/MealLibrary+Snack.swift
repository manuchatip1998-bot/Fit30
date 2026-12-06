//
//  MealLibrary+Snack.swift
//  Fit30
//
//  10 protein snacks (~400 kcal · ~35 g protein · ~40 g carbs · 11 g fat).
//  G6PD-safe: no fava/broad beans, no peanuts, no soy-bean products.
//

import Foundation

extension MealLibrary {
    static let snacks: [Meal] = [
        Meal(
            id: "s_whey_banana_almonds",
            name: "Whey Shake, Banana & Almonds",
            type: .snack,
            summary: "The fastest post-workout snack: whey in milk with a banana and a few almonds.",
            protein: 34, carbs: 41, fat: 11,
            cookingMinutes: 2,
            ingredients: [
                Ingredient("Whey protein", 1, .scoop, .supplements),
                Ingredient("Low-fat milk", 200, .ml, .dairyEggs),
                Ingredient("Banana", 1, .piece, .produce),
                Ingredient("Almonds", 12, .g, .pantry)
            ],
            instructions: [
                "Shake the whey with cold milk for 15 seconds.",
                "Peel the banana.",
                "Enjoy with the almonds — ideally within an hour after training."
            ],
            tags: ["Post-Workout", "Quick", "No-Cook"],
            symbol: "bolt.fill"
        ),
        Meal(
            id: "s_greek_yogurt_berries",
            name: "Greek Yogurt, Berries & Granola",
            type: .snack,
            summary: "Thick yogurt layered with strawberries, granola and walnuts.",
            protein: 35, carbs: 40, fat: 11,
            cookingMinutes: 3,
            ingredients: [
                Ingredient("Greek yogurt (0%)", 250, .g, .dairyEggs),
                Ingredient("Whey protein (vanilla)", 0.33, .scoop, .supplements),
                Ingredient("Strawberries", 100, .g, .produce),
                Ingredient("Low-sugar granola", 25, .g, .grains),
                Ingredient("Walnuts", 10, .g, .pantry),
                Ingredient("Honey", 1, .tsp, .pantry)
            ],
            instructions: [
                "Stir the whey into the yogurt.",
                "Layer with sliced strawberries and granola in a glass.",
                "Top with walnuts and a little honey."
            ],
            tags: ["No-Cook", "Quick"],
            symbol: "cup.and.saucer.fill"
        ),
        Meal(
            id: "s_cottage_pineapple",
            name: "Cottage Cheese, Pineapple & Rice Cakes",
            type: .snack,
            summary: "Creamy cottage cheese with sweet pineapple on crunchy rice cakes.",
            protein: 33, carbs: 42, fat: 11,
            cookingMinutes: 3,
            ingredients: [
                Ingredient("Low-fat cottage cheese", 220, .g, .dairyEggs),
                Ingredient("Pineapple", 120, .g, .produce),
                Ingredient("Rice cakes", 2, .piece, .grains),
                Ingredient("Whole egg, boiled", 1, .piece, .dairyEggs),
                Ingredient("Pumpkin seeds", 8, .g, .pantry)
            ],
            instructions: [
                "Spread the cottage cheese over the rice cakes.",
                "Top with diced pineapple and pumpkin seeds.",
                "Serve with the boiled egg on the side."
            ],
            tags: ["No-Cook", "Quick"],
            symbol: "carrot.fill"
        ),
        Meal(
            id: "s_tuna_crackers",
            name: "Tuna Salad & Wholegrain Crackers",
            type: .snack,
            summary: "Lemon-pepper tuna salad with crunchy crackers and cucumber sticks.",
            protein: 36, carbs: 39, fat: 11,
            cookingMinutes: 5,
            ingredients: [
                Ingredient("Tuna in water, drained", 130, .g, .protein),
                Ingredient("Wholegrain crackers", 40, .g, .grains),
                Ingredient("Light mayonnaise", 1, .tbsp, .pantry),
                Ingredient("Greek yogurt (0%)", 30, .g, .dairyEggs),
                Ingredient("Cucumber", 100, .g, .produce),
                Ingredient("Lemon", 0.25, .piece, .produce),
                Ingredient("Apple", 0.5, .piece, .produce)
            ],
            instructions: [
                "Mix the tuna with mayonnaise, yogurt, lemon juice and black pepper.",
                "Cut the cucumber into sticks.",
                "Scoop the tuna onto crackers; serve with cucumber and apple slices."
            ],
            tags: ["Omega-3", "Quick"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "s_eggs_sweet_potato",
            name: "Boiled Eggs & Baked Sweet Potato",
            type: .snack,
            summary: "Two whole eggs, extra egg whites and a warm sweet potato with a yogurt dip.",
            protein: 33, carbs: 42, fat: 11,
            cookingMinutes: 15,
            ingredients: [
                Ingredient("Whole eggs", 2, .piece, .dairyEggs),
                Ingredient("Egg whites, boiled", 3, .piece, .dairyEggs),
                Ingredient("Sweet potato", 180, .g, .produce),
                Ingredient("Greek yogurt (0%)", 60, .g, .dairyEggs),
                Ingredient("Paprika & chives", 1, .tsp, .spices)
            ],
            instructions: [
                "Microwave or bake the sweet potato until soft (6 minutes in the microwave).",
                "Boil 5 eggs for 9 minutes, cool and peel. Keep 2 whole and use only the whites of the other 3.",
                "Mix the yogurt with paprika, chives and salt.",
                "Serve the eggs and sweet potato with the dip."
            ],
            tags: ["Gluten-Free", "Meal Prep"],
            symbol: "carrot.fill"
        ),
        Meal(
            id: "s_chicken_rice_ball",
            name: "Chicken Onigiri Rice Balls",
            type: .snack,
            summary: "Portable rice balls stuffed with shredded chicken and wrapped in nori.",
            protein: 35, carbs: 40, fat: 11,
            cookingMinutes: 15,
            ingredients: [
                Ingredient("Cooked chicken breast, shredded", 100, .g, .protein),
                Ingredient("Cooked sushi rice", 130, .g, .grains),
                Ingredient("Nori sheet", 1, .piece, .pantry),
                Ingredient("Light mayonnaise", 1, .tbsp, .pantry),
                Ingredient("Sesame seeds", 5, .g, .pantry),
                Ingredient("Egg white, boiled", 1, .piece, .dairyEggs)
            ],
            instructions: [
                "Mix the chicken with mayonnaise and a pinch of salt.",
                "Wet your hands, flatten a portion of rice, add the filling and shape into a triangle.",
                "Wrap with a strip of nori and sprinkle with sesame seeds.",
                "Enjoy with the boiled egg white."
            ],
            tags: ["On the Go", "Meal Prep"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "s_chocolate_chia_pudding",
            name: "Chocolate Protein Chia Pudding",
            type: .snack,
            summary: "Rich cocoa chia pudding made with whey and milk, topped with banana.",
            protein: 35, carbs: 40, fat: 11,
            cookingMinutes: 5,
            ingredients: [
                Ingredient("Whey protein (chocolate)", 1, .scoop, .supplements),
                Ingredient("Low-fat milk", 220, .ml, .dairyEggs),
                Ingredient("Chia seeds", 15, .g, .pantry),
                Ingredient("Unsweetened cocoa powder", 1, .tbsp, .pantry),
                Ingredient("Banana", 0.5, .piece, .produce),
                Ingredient("Rolled oats", 15, .g, .grains)
            ],
            instructions: [
                "Whisk the whey, cocoa and milk until smooth.",
                "Stir in the chia seeds and oats.",
                "Refrigerate for at least 2 hours (or overnight).",
                "Top with sliced banana before eating."
            ],
            tags: ["Meal Prep", "Sweet Tooth", "No-Cook"],
            symbol: "birthday.cake.fill"
        ),
        Meal(
            id: "s_turkey_rollups",
            name: "Turkey & Cheese Roll-Ups with Fruit",
            type: .snack,
            summary: "Turkey breast and light cheese rolled in a small wrap, with an apple.",
            protein: 34, carbs: 41, fat: 11,
            cookingMinutes: 5,
            ingredients: [
                Ingredient("Turkey breast slices", 100, .g, .protein),
                Ingredient("Light cheese slice", 2, .slice, .dairyEggs),
                Ingredient("Small wholewheat tortilla", 1, .piece, .grains),
                Ingredient("Mustard", 1, .tsp, .spices),
                Ingredient("Lettuce", 20, .g, .produce),
                Ingredient("Apple", 1, .piece, .produce),
                Ingredient("Almonds", 6, .g, .pantry)
            ],
            instructions: [
                "Spread the tortilla with mustard.",
                "Layer lettuce, turkey and cheese, then roll tightly and slice into pinwheels.",
                "Serve with the apple and almonds."
            ],
            tags: ["On the Go", "Quick"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "s_oat_protein_bites",
            name: "Oat & Whey Protein Bites",
            type: .snack,
            summary: "No-bake bites of oats, whey, almond butter and dark chocolate.",
            protein: 33, carbs: 42, fat: 11,
            cookingMinutes: 10,
            ingredients: [
                Ingredient("Rolled oats", 35, .g, .grains),
                Ingredient("Whey protein", 1, .scoop, .supplements),
                Ingredient("Almond butter", 10, .g, .pantry),
                Ingredient("Honey", 1, .tbsp, .pantry),
                Ingredient("Dark chocolate chips", 8, .g, .pantry),
                Ingredient("Low-fat milk", 60, .ml, .dairyEggs)
            ],
            instructions: [
                "Mix the oats and whey in a bowl.",
                "Add the almond butter, honey and milk; stir into a thick dough.",
                "Fold in the chocolate chips and roll into 6 balls.",
                "Chill for 20 minutes. Store up to 4 days in the fridge."
            ],
            tags: ["Meal Prep", "Sweet Tooth"],
            symbol: "birthday.cake.fill"
        ),
        Meal(
            id: "s_egg_salad_sandwich",
            name: "Greek-Yogurt Egg Salad Sandwich",
            type: .snack,
            summary: "Light egg salad made with Greek yogurt on wholegrain bread.",
            protein: 35, carbs: 40, fat: 11,
            cookingMinutes: 12,
            ingredients: [
                Ingredient("Whole eggs", 2, .piece, .dairyEggs),
                Ingredient("Egg whites, boiled", 3, .piece, .dairyEggs),
                Ingredient("Greek yogurt (0%)", 60, .g, .dairyEggs),
                Ingredient("Wholegrain bread", 2, .slice, .grains),
                Ingredient("Dijon mustard", 1, .tsp, .spices),
                Ingredient("Lettuce & tomato", 60, .g, .produce),
                Ingredient("Orange", 1, .piece, .produce)
            ],
            instructions: [
                "Boil the eggs for 9 minutes, cool and peel.",
                "Chop the eggs and mix with yogurt, mustard, salt and pepper.",
                "Fill the bread with egg salad, lettuce and tomato.",
                "Serve with an orange."
            ],
            tags: ["Vegetarian", "Meal Prep"],
            symbol: "sun.max.fill"
        )
    ]
}
