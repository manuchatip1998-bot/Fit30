//
//  MealLibrary+Lunch.swift
//  Fit30
//
//  15 lunches (~665 kcal · ~55 g protein · ~65 g carbs · 20.5 g fat).
//  Thai favourites rebuilt for fat loss + easy international staples.
//  G6PD-safe: no fava/broad beans, no peanuts, no soy-bean products.
//

import Foundation

extension MealLibrary {
    static let lunches: [Meal] = [
        Meal(
            id: "l_khao_man_gai",
            name: "Khao Man Gai Lite",
            type: .lunch,
            summary: "Hainanese-style poached chicken over fragrant jasmine rice with a ginger-chili sauce.",
            protein: 55, carbs: 65, fat: 20.5,
            cookingMinutes: 35,
            ingredients: [
                Ingredient("Chicken breast, skinless", 200, .g, .protein),
                Ingredient("Jasmine rice (uncooked)", 75, .g, .grains),
                Ingredient("Fresh ginger", 25, .g, .produce),
                Ingredient("Garlic", 4, .clove, .produce),
                Ingredient("Pandan leaf", 1, .piece, .produce),
                Ingredient("Rice bran oil", 1, .tbsp, .pantry),
                Ingredient("Red chili", 2, .piece, .produce),
                Ingredient("Rice vinegar", 1, .tbsp, .spices),
                Ingredient("Cucumber", 100, .g, .produce),
                Ingredient("Coriander", 5, .g, .produce)
            ],
            instructions: [
                "Poach the chicken breast with half the ginger and two garlic cloves in barely simmering water for 15 minutes. Rest, then slice.",
                "Fry the remaining garlic in the oil, add the rinsed rice and stir 1 minute.",
                "Cook the rice with 150 ml of the poaching broth and the pandan leaf until fluffy.",
                "Pound the remaining ginger, chili, vinegar and a pinch of sugar into a sauce.",
                "Serve chicken over rice with cucumber, coriander and the sauce on the side."
            ],
            tags: ["Thai", "Meal Prep"],
            symbol: "fork.knife"
        ),
        Meal(
            id: "l_gai_pad_krapow",
            name: "Gai Pad Krapow with Egg Whites",
            type: .lunch,
            summary: "Spicy holy-basil chicken stir-fry with jasmine rice and a crispy fried egg.",
            protein: 56, carbs: 64, fat: 20.5,
            cookingMinutes: 15,
            ingredients: [
                Ingredient("Chicken breast, minced", 180, .g, .protein),
                Ingredient("Cooked jasmine rice", 200, .g, .grains),
                Ingredient("Whole egg", 1, .piece, .dairyEggs),
                Ingredient("Liquid egg whites", 80, .ml, .dairyEggs),
                Ingredient("Holy basil leaves", 20, .g, .produce),
                Ingredient("Bird's eye chili", 3, .piece, .produce),
                Ingredient("Garlic", 4, .clove, .produce),
                Ingredient("Oyster sauce", 1, .tbsp, .spices),
                Ingredient("Fish sauce", 1, .tsp, .spices),
                Ingredient("Rice bran oil", 2, .tsp, .pantry)
            ],
            instructions: [
                "Pound the garlic and chili into a rough paste.",
                "Heat 1 tsp oil until smoking, fry the paste 20 seconds, add the chicken and stir-fry until cooked.",
                "Season with oyster sauce, fish sauce and a splash of water; toss in the holy basil.",
                "Fry the egg in the remaining oil until crispy; scramble the egg whites alongside.",
                "Serve over rice topped with the fried egg."
            ],
            tags: ["Thai", "Quick", "Spicy"],
            symbol: "flame.fill"
        ),
        Meal(
            id: "l_tom_yum_goong",
            name: "Tom Yum Goong with Rice",
            type: .lunch,
            summary: "Hot-and-sour prawn soup with mushrooms, lemongrass and lime, served with rice.",
            protein: 54, carbs: 66, fat: 20.5,
            cookingMinutes: 25,
            ingredients: [
                Ingredient("King prawns, peeled", 260, .g, .protein),
                Ingredient("Cooked jasmine rice", 200, .g, .grains),
                Ingredient("Straw or oyster mushrooms", 120, .g, .produce),
                Ingredient("Lemongrass", 2, .piece, .produce),
                Ingredient("Galangal", 20, .g, .produce),
                Ingredient("Kaffir lime leaves", 4, .piece, .produce),
                Ingredient("Thai chili paste (nam prik pao)", 1, .tbsp, .spices),
                Ingredient("Evaporated milk", 30, .ml, .dairyEggs),
                Ingredient("Lime juice", 2, .tbsp, .produce),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Rice bran oil", 1, .tsp, .pantry)
            ],
            instructions: [
                "Bring 600 ml water to a boil with bruised lemongrass, galangal slices and torn lime leaves.",
                "Add the mushrooms and chili paste; simmer 3 minutes.",
                "Add the prawns and cook just until pink (about 2 minutes).",
                "Remove from heat, stir in fish sauce, lime juice and evaporated milk.",
                "Serve hot with jasmine rice."
            ],
            tags: ["Thai", "Seafood", "Spicy"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "l_larb_gai",
            name: "Larb Gai with Sticky Rice",
            type: .lunch,
            summary: "Isaan minced-chicken salad with toasted rice, lime and herbs, plus sticky rice.",
            protein: 55, carbs: 65, fat: 20.5,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Chicken breast, minced", 200, .g, .protein),
                Ingredient("Cooked sticky rice", 150, .g, .grains),
                Ingredient("Toasted rice powder", 1, .tbsp, .grains),
                Ingredient("Shallots", 2, .piece, .produce),
                Ingredient("Spring onion", 15, .g, .produce),
                Ingredient("Coriander & sawtooth coriander", 15, .g, .produce),
                Ingredient("Lime juice", 2, .tbsp, .produce),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Dried chili flakes", 1, .tsp, .spices),
                Ingredient("Cashew nuts, chopped", 12, .g, .pantry),
                Ingredient("Rice bran oil", 2, .tsp, .pantry),
                Ingredient("Cabbage & cucumber", 150, .g, .produce)
            ],
            instructions: [
                "Cook the chicken mince in the oil with a splash of water, breaking it up, until just cooked.",
                "Off the heat, season with fish sauce, lime juice and chili flakes.",
                "Fold in sliced shallots, spring onion, herbs, toasted rice powder and cashews.",
                "Serve with sticky rice, cabbage wedges and cucumber."
            ],
            tags: ["Thai", "Isaan", "Spicy"],
            symbol: "leaf.fill"
        ),
        Meal(
            id: "l_salmon_poke_bowl",
            name: "Salmon & Prawn Poke Bowl",
            type: .lunch,
            summary: "Fresh salmon and prawns over rice with mango, cucumber, seaweed and sesame.",
            protein: 53, carbs: 67, fat: 20.5,
            cookingMinutes: 15,
            ingredients: [
                Ingredient("Salmon fillet (sashimi grade or cooked)", 110, .g, .protein),
                Ingredient("Cooked prawns", 110, .g, .protein),
                Ingredient("Cooked sushi rice", 200, .g, .grains),
                Ingredient("Mango", 80, .g, .produce),
                Ingredient("Cucumber", 80, .g, .produce),
                Ingredient("Carrot, shredded", 50, .g, .produce),
                Ingredient("Nori sheet", 1, .piece, .pantry),
                Ingredient("Sesame seeds", 5, .g, .pantry),
                Ingredient("Rice vinegar", 1, .tbsp, .spices),
                Ingredient("Lime & chili dressing", 1, .tbsp, .spices)
            ],
            instructions: [
                "Season the warm rice with rice vinegar and let it cool slightly.",
                "Cube the salmon (or pan-sear it 2 minutes per side if you prefer it cooked).",
                "Arrange rice in a bowl and top with salmon, prawns, mango, cucumber and carrot.",
                "Finish with sliced nori, sesame seeds and the lime–chili dressing."
            ],
            tags: ["Omega-3", "Seafood", "No-Cook"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "l_chicken_burrito_bowl",
            name: "Chicken Burrito Bowl (No Beans)",
            type: .lunch,
            summary: "Smoky grilled chicken over brown rice with corn, salsa, avocado and yogurt crema.",
            protein: 56, carbs: 64, fat: 20.5,
            cookingMinutes: 25,
            ingredients: [
                Ingredient("Chicken breast, skinless", 190, .g, .protein),
                Ingredient("Cooked brown rice", 180, .g, .grains),
                Ingredient("Sweet corn", 60, .g, .produce),
                Ingredient("Tomato salsa", 60, .g, .pantry),
                Ingredient("Avocado", 40, .g, .produce),
                Ingredient("Greek yogurt (0%)", 50, .g, .dairyEggs),
                Ingredient("Light cheddar, grated", 15, .g, .dairyEggs),
                Ingredient("Romaine lettuce", 60, .g, .produce),
                Ingredient("Taco seasoning", 1, .tsp, .spices),
                Ingredient("Olive oil", 1, .tsp, .pantry)
            ],
            instructions: [
                "Rub the chicken with taco seasoning and oil; grill or pan-fry 5–6 minutes per side. Rest and slice.",
                "Warm the brown rice and corn.",
                "Mix the yogurt with lime juice and a pinch of salt for the crema.",
                "Build the bowl: lettuce, rice, corn, chicken, salsa, avocado, cheese and crema."
            ],
            tags: ["Meal Prep", "Gluten-Free"],
            symbol: "fork.knife"
        ),
        Meal(
            id: "l_beef_broccoli",
            name: "Lean Beef & Broccoli Stir-Fry",
            type: .lunch,
            summary: "Tender lean beef and broccoli in a light garlic–oyster sauce with jasmine rice.",
            protein: 55, carbs: 65, fat: 20.5,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Lean beef (sirloin), sliced", 180, .g, .protein),
                Ingredient("Broccoli florets", 180, .g, .produce),
                Ingredient("Cooked jasmine rice", 200, .g, .grains),
                Ingredient("Garlic", 3, .clove, .produce),
                Ingredient("Oyster sauce", 1.5, .tbsp, .spices),
                Ingredient("Cornstarch", 1, .tsp, .pantry),
                Ingredient("Rice bran oil", 2, .tsp, .pantry)
            ],
            instructions: [
                "Toss the beef with cornstarch and a little water.",
                "Blanch the broccoli for 1 minute and drain.",
                "Stir-fry the garlic in hot oil, add the beef and sear 2 minutes.",
                "Add broccoli, oyster sauce and 2 tbsp water; toss until glossy.",
                "Serve over jasmine rice."
            ],
            tags: ["Quick", "Iron-Rich"],
            symbol: "flame.fill"
        ),
        Meal(
            id: "l_tuna_pasta_salad",
            name: "Mediterranean Tuna Pasta Salad",
            type: .lunch,
            summary: "Wholewheat pasta with tuna, tomatoes, olives, cucumber and a lemon dressing.",
            protein: 57, carbs: 63, fat: 20.5,
            cookingMinutes: 15,
            ingredients: [
                Ingredient("Wholewheat pasta (dry)", 80, .g, .grains),
                Ingredient("Tuna in water, drained", 180, .g, .protein),
                Ingredient("Cherry tomatoes", 100, .g, .produce),
                Ingredient("Cucumber", 80, .g, .produce),
                Ingredient("Black olives", 25, .g, .pantry),
                Ingredient("Red onion", 30, .g, .produce),
                Ingredient("Feta, crumbled", 20, .g, .dairyEggs),
                Ingredient("Extra-virgin olive oil", 1, .tbsp, .pantry),
                Ingredient("Lemon", 0.5, .piece, .produce),
                Ingredient("Dried oregano", 1, .tsp, .spices)
            ],
            instructions: [
                "Cook the pasta until al dente, rinse under cold water and drain.",
                "Whisk the olive oil, lemon juice, oregano, salt and pepper.",
                "Toss pasta with tuna, tomatoes, cucumber, olives and onion.",
                "Dress, top with feta and chill until lunch."
            ],
            tags: ["Meal Prep", "No-Reheat"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "l_chicken_shawarma_wrap",
            name: "Chicken Shawarma Wrap",
            type: .lunch,
            summary: "Spiced chicken in a wholewheat wrap with garlic yogurt sauce and crunchy salad.",
            protein: 55, carbs: 65, fat: 20.5,
            cookingMinutes: 25,
            ingredients: [
                Ingredient("Chicken breast, skinless", 180, .g, .protein),
                Ingredient("Large wholewheat tortilla", 1, .piece, .grains),
                Ingredient("Greek yogurt (0%)", 80, .g, .dairyEggs),
                Ingredient("Garlic", 1, .clove, .produce),
                Ingredient("Shawarma spice mix", 2, .tsp, .spices),
                Ingredient("Lettuce, tomato & red onion", 120, .g, .produce),
                Ingredient("Pickled cucumber", 40, .g, .pantry),
                Ingredient("Olive oil", 2, .tsp, .pantry),
                Ingredient("Grapes", 120, .g, .produce)
            ],
            instructions: [
                "Marinate the chicken in spice mix, lemon and 1 tsp oil for at least 10 minutes.",
                "Pan-fry or grill the chicken 6 minutes per side; slice thinly.",
                "Mix the yogurt with grated garlic and salt.",
                "Fill the warm wrap with salad, chicken, pickles and garlic sauce; roll and toast.",
                "Serve with grapes."
            ],
            tags: ["On the Go"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "l_khao_pad_goong",
            name: "High-Protein Shrimp Fried Rice",
            type: .lunch,
            summary: "Thai-style fried rice packed with shrimp, egg whites and vegetables.",
            protein: 54, carbs: 66, fat: 20.5,
            cookingMinutes: 15,
            ingredients: [
                Ingredient("Shrimp, peeled", 180, .g, .protein),
                Ingredient("Cooked jasmine rice (day-old)", 220, .g, .grains),
                Ingredient("Whole egg", 1, .piece, .dairyEggs),
                Ingredient("Liquid egg whites", 120, .ml, .dairyEggs),
                Ingredient("Chinese kale or broccoli", 80, .g, .produce),
                Ingredient("Onion", 40, .g, .produce),
                Ingredient("Garlic", 3, .clove, .produce),
                Ingredient("Fish sauce", 2, .tsp, .spices),
                Ingredient("Rice bran oil", 2, .tsp, .pantry),
                Ingredient("Lime wedge & cucumber", 80, .g, .produce)
            ],
            instructions: [
                "Stir-fry the garlic and onion in hot oil, add the shrimp and cook 1 minute.",
                "Push aside, scramble the egg and egg whites.",
                "Add the cold rice and greens; toss on high heat for 3 minutes.",
                "Season with fish sauce and white pepper. Serve with lime and cucumber."
            ],
            tags: ["Thai", "Seafood", "Quick"],
            symbol: "frying.pan.fill"
        ),
        Meal(
            id: "l_yum_woon_sen",
            name: "Yum Woon Sen (Glass Noodle Salad)",
            type: .lunch,
            summary: "Tangy glass-noodle salad with shrimp, lean pork, tomato, celery and cashews.",
            protein: 53, carbs: 67, fat: 20.5,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Glass noodles (dry)", 60, .g, .grains),
                Ingredient("Shrimp, peeled", 120, .g, .protein),
                Ingredient("Lean pork mince", 100, .g, .protein),
                Ingredient("Tomato", 80, .g, .produce),
                Ingredient("Chinese celery", 30, .g, .produce),
                Ingredient("Red onion", 30, .g, .produce),
                Ingredient("Cashew nuts", 15, .g, .pantry),
                Ingredient("Lime juice", 2, .tbsp, .produce),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Bird's eye chili", 2, .piece, .produce),
                Ingredient("Pineapple", 100, .g, .produce)
            ],
            instructions: [
                "Soak the glass noodles 10 minutes, then blanch 1 minute and drain.",
                "Poach the pork mince and shrimp in a little water until just cooked; drain.",
                "Mix lime juice, fish sauce, chili and a pinch of sugar for the dressing.",
                "Toss noodles, pork, shrimp, tomato, celery and onion with the dressing.",
                "Top with toasted cashews; enjoy the pineapple for dessert."
            ],
            tags: ["Thai", "Seafood", "Spicy"],
            symbol: "leaf.fill"
        ),
        Meal(
            id: "l_turkey_club",
            name: "Turkey & Avocado Club Sandwich",
            type: .lunch,
            summary: "Triple-decker wholegrain sandwich with roast turkey, avocado and crunchy salad.",
            protein: 56, carbs: 64, fat: 20.5,
            cookingMinutes: 10,
            ingredients: [
                Ingredient("Roast turkey breast", 150, .g, .protein),
                Ingredient("Wholegrain bread", 3, .slice, .grains),
                Ingredient("Avocado", 40, .g, .produce),
                Ingredient("Light mayonnaise", 1, .tbsp, .pantry),
                Ingredient("Tomato", 80, .g, .produce),
                Ingredient("Lettuce", 30, .g, .produce),
                Ingredient("Light cheese slice", 1, .slice, .dairyEggs),
                Ingredient("Apple", 1, .piece, .produce)
            ],
            instructions: [
                "Toast the bread slices.",
                "Spread one slice with mayonnaise and another with mashed avocado.",
                "Layer turkey, cheese, tomato and lettuce between the three slices.",
                "Secure with skewers, cut into quarters and serve with the apple."
            ],
            tags: ["Quick", "On the Go"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "l_chicken_quinoa_salad",
            name: "Grilled Chicken Quinoa Salad",
            type: .lunch,
            summary: "Warm quinoa, roasted sweet potato and grilled chicken with spinach and feta.",
            protein: 55, carbs: 65, fat: 20.5,
            cookingMinutes: 30,
            ingredients: [
                Ingredient("Chicken breast, skinless", 180, .g, .protein),
                Ingredient("Cooked quinoa", 170, .g, .grains),
                Ingredient("Sweet potato, cubed", 120, .g, .produce),
                Ingredient("Baby spinach", 50, .g, .produce),
                Ingredient("Feta, crumbled", 20, .g, .dairyEggs),
                Ingredient("Red bell pepper", 60, .g, .produce),
                Ingredient("Olive oil", 2, .tsp, .pantry),
                Ingredient("Lemon", 0.5, .piece, .produce),
                Ingredient("Dijon mustard", 1, .tsp, .spices)
            ],
            instructions: [
                "Roast the sweet potato with 1 tsp oil at 200 °C for 20 minutes.",
                "Season and grill the chicken 5–6 minutes per side; slice.",
                "Whisk the remaining oil, lemon juice and mustard.",
                "Toss quinoa, spinach, pepper and sweet potato with the dressing; top with chicken and feta."
            ],
            tags: ["Meal Prep", "Gluten-Free"],
            symbol: "leaf.fill"
        ),
        Meal(
            id: "l_gai_yang_som_tam",
            name: "Gai Yang with Som Tam & Sticky Rice",
            type: .lunch,
            summary: "Lemongrass grilled chicken with green papaya salad (no peanuts) and sticky rice.",
            protein: 55, carbs: 65, fat: 20.5,
            cookingMinutes: 30,
            ingredients: [
                Ingredient("Chicken breast, skinless", 200, .g, .protein),
                Ingredient("Cooked sticky rice", 140, .g, .grains),
                Ingredient("Green papaya, shredded", 150, .g, .produce),
                Ingredient("Carrot, shredded", 40, .g, .produce),
                Ingredient("Cherry tomatoes", 60, .g, .produce),
                Ingredient("Lemongrass", 1, .piece, .produce),
                Ingredient("Garlic", 3, .clove, .produce),
                Ingredient("Lime juice", 2, .tbsp, .produce),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Palm sugar", 1, .tsp, .pantry),
                Ingredient("Cashew nuts", 10, .g, .pantry),
                Ingredient("Rice bran oil", 2, .tsp, .pantry)
            ],
            instructions: [
                "Marinate the chicken with pounded lemongrass, garlic, fish sauce and oil for 20 minutes.",
                "Grill or air-fry at 200 °C for 16–18 minutes, turning once.",
                "Pound garlic and chili, then lightly bruise papaya, carrot and tomatoes with lime, fish sauce and palm sugar.",
                "Top the salad with crushed cashews (instead of peanuts) and serve with chicken and sticky rice."
            ],
            tags: ["Thai", "Isaan"],
            symbol: "flame.fill"
        ),
        Meal(
            id: "l_moo_pad_khing",
            name: "Ginger Pork Stir-Fry (Moo Pad Khing)",
            type: .lunch,
            summary: "Lean pork stir-fried with fresh ginger, wood-ear mushrooms and onion over rice.",
            protein: 54, carbs: 66, fat: 20.5,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Lean pork loin, sliced", 180, .g, .protein),
                Ingredient("Cooked jasmine rice", 210, .g, .grains),
                Ingredient("Fresh ginger, julienned", 30, .g, .produce),
                Ingredient("Wood-ear mushrooms", 60, .g, .produce),
                Ingredient("Onion", 60, .g, .produce),
                Ingredient("Spring onion", 15, .g, .produce),
                Ingredient("Oyster sauce", 1, .tbsp, .spices),
                Ingredient("Fish sauce", 1, .tsp, .spices),
                Ingredient("Rice bran oil", 2, .tsp, .pantry)
            ],
            instructions: [
                "Stir-fry the ginger in hot oil until fragrant.",
                "Add the pork and cook on high heat until browned.",
                "Add onion and mushrooms with a splash of water; cook 2 minutes.",
                "Season with oyster sauce and fish sauce, toss in spring onion and serve with rice."
            ],
            tags: ["Thai", "Quick"],
            symbol: "frying.pan.fill"
        )
    ]
}
