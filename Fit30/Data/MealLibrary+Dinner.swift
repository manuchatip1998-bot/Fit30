//
//  MealLibrary+Dinner.swift
//  Fit30
//
//  15 dinners (~610 kcal · ~53 g protein · ~55 g carbs · 20 g fat).
//  G6PD-safe: no fava/broad beans, no peanuts, no soy-bean products.
//

import Foundation

extension MealLibrary {
    static let dinners: [Meal] = [
        Meal(
            id: "d_salmon_cod_rice",
            name: "Lemon-Garlic Salmon & Cod with Jasmine Rice",
            type: .dinner,
            summary: "Oven-baked salmon and cod with lemon, garlic and steamed greens over rice.",
            protein: 53, carbs: 55, fat: 20,
            cookingMinutes: 25,
            ingredients: [
                Ingredient("Salmon fillet", 100, .g, .protein),
                Ingredient("Cod fillet", 150, .g, .protein),
                Ingredient("Cooked jasmine rice", 170, .g, .grains),
                Ingredient("Broccoli", 150, .g, .produce),
                Ingredient("Garlic", 2, .clove, .produce),
                Ingredient("Lemon", 0.5, .piece, .produce),
                Ingredient("Olive oil", 1, .tsp, .pantry),
                Ingredient("Fresh dill or parsley", 5, .g, .spices)
            ],
            instructions: [
                "Heat the oven to 200 °C. Place the salmon and cod on a lined tray.",
                "Top with sliced garlic, lemon slices, olive oil, salt and pepper.",
                "Bake for 12–14 minutes until the fish flakes easily.",
                "Steam the broccoli for 4 minutes.",
                "Serve the fish over rice with broccoli and fresh herbs."
            ],
            tags: ["Omega-3", "Seafood"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "d_gaeng_som_pla",
            name: "Thai Sour Curry with Fish (Gaeng Som)",
            type: .dinner,
            summary: "Tangy tamarind curry with white fish and vegetables, plus a Thai omelette and rice.",
            protein: 53, carbs: 55, fat: 20,
            cookingMinutes: 30,
            ingredients: [
                Ingredient("White fish (snapper or basa)", 200, .g, .protein),
                Ingredient("Whole eggs", 2, .piece, .dairyEggs),
                Ingredient("Cooked jasmine rice", 170, .g, .grains),
                Ingredient("Sour curry paste (gaeng som)", 1.5, .tbsp, .spices),
                Ingredient("Tamarind paste", 1, .tbsp, .pantry),
                Ingredient("Green papaya or cabbage", 120, .g, .produce),
                Ingredient("Carrot", 60, .g, .produce),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Rice bran oil", 2, .tsp, .pantry)
            ],
            instructions: [
                "Dissolve the curry paste in 500 ml boiling water; add papaya/cabbage and carrot and simmer 8 minutes.",
                "Add the fish in chunks and simmer 4 minutes without stirring too much.",
                "Season with tamarind, fish sauce and a pinch of palm sugar until sour-salty.",
                "Beat the eggs with a dash of fish sauce and fry in the oil as a fluffy Thai omelette.",
                "Serve curry, omelette and rice together."
            ],
            tags: ["Thai", "Seafood", "Spicy"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "d_green_curry_chicken",
            name: "Light Green Curry Chicken",
            type: .dinner,
            summary: "Fragrant green curry with chicken breast, Thai eggplant and basil in light coconut milk.",
            protein: 54, carbs: 54, fat: 20,
            cookingMinutes: 25,
            ingredients: [
                Ingredient("Chicken breast, sliced", 200, .g, .protein),
                Ingredient("Light coconut milk", 100, .ml, .pantry),
                Ingredient("Green curry paste", 1, .tbsp, .spices),
                Ingredient("Thai eggplant", 100, .g, .produce),
                Ingredient("Thai basil", 10, .g, .produce),
                Ingredient("Kaffir lime leaves", 3, .piece, .produce),
                Ingredient("Cooked jasmine rice", 160, .g, .grains),
                Ingredient("Fish sauce", 2, .tsp, .spices),
                Ingredient("Rice bran oil", 1, .tsp, .pantry)
            ],
            instructions: [
                "Fry the curry paste in the oil for 1 minute until fragrant.",
                "Add half the coconut milk and cook until the oil separates.",
                "Add chicken, eggplant, lime leaves, the rest of the coconut milk and 150 ml water; simmer 10 minutes.",
                "Season with fish sauce, stir in Thai basil and serve with rice."
            ],
            tags: ["Thai", "Comfort", "Spicy"],
            symbol: "flame.fill"
        ),
        Meal(
            id: "d_steak_sweet_potato",
            name: "Sirloin Steak, Sweet Potato & Asparagus",
            type: .dinner,
            summary: "Pan-seared lean steak with roasted sweet potato wedges and garlicky asparagus.",
            protein: 53, carbs: 55, fat: 20,
            cookingMinutes: 35,
            ingredients: [
                Ingredient("Lean sirloin steak", 180, .g, .protein),
                Ingredient("Sweet potato", 240, .g, .produce),
                Ingredient("Asparagus", 120, .g, .produce),
                Ingredient("Greek yogurt (0%)", 50, .g, .dairyEggs),
                Ingredient("Garlic", 2, .clove, .produce),
                Ingredient("Olive oil", 1.5, .tsp, .pantry),
                Ingredient("Rosemary & black pepper", 1, .tsp, .spices)
            ],
            instructions: [
                "Cut the sweet potato into wedges, toss with half the oil and roast at 210 °C for 25 minutes.",
                "Season the steak and sear in a hot pan 3–4 minutes per side for medium; rest 5 minutes.",
                "Sauté the asparagus with garlic in the remaining oil.",
                "Mix the yogurt with herbs and pepper as a sauce; serve everything together."
            ],
            tags: ["Iron-Rich", "Gluten-Free"],
            symbol: "flame.fill"
        ),
        Meal(
            id: "d_goong_kratiem",
            name: "Garlic Pepper Shrimp (Goong Kratiem)",
            type: .dinner,
            summary: "Crispy garlic and black-pepper shrimp with jasmine rice and cucumber.",
            protein: 54, carbs: 54, fat: 20,
            cookingMinutes: 15,
            ingredients: [
                Ingredient("Shrimp, peeled", 250, .g, .protein),
                Ingredient("Cooked jasmine rice", 170, .g, .grains),
                Ingredient("Garlic, chopped", 8, .clove, .produce),
                Ingredient("Black pepper, coarse", 1, .tsp, .spices),
                Ingredient("Oyster sauce", 1, .tsp, .spices),
                Ingredient("Fish sauce", 1, .tsp, .spices),
                Ingredient("Rice bran oil", 1, .tbsp, .pantry),
                Ingredient("Cucumber", 100, .g, .produce),
                Ingredient("Coriander root", 1, .piece, .produce)
            ],
            instructions: [
                "Pound the garlic, coriander root and pepper into a coarse paste.",
                "Fry the paste in the oil over medium heat until light golden.",
                "Add the shrimp and stir-fry 2–3 minutes until just cooked.",
                "Season with oyster sauce and fish sauce; serve with rice and cucumber."
            ],
            tags: ["Thai", "Seafood", "Quick"],
            symbol: "frying.pan.fill"
        ),
        Meal(
            id: "d_gai_yang_jaew",
            name: "Grilled Chicken with Nam Jim Jaew",
            type: .dinner,
            summary: "Charred marinated chicken with smoky tamarind dipping sauce and sticky rice.",
            protein: 52, carbs: 56, fat: 20,
            cookingMinutes: 30,
            ingredients: [
                Ingredient("Chicken thigh, skinless & trimmed", 200, .g, .protein),
                Ingredient("Cooked sticky rice", 130, .g, .grains),
                Ingredient("Garlic & coriander root", 15, .g, .produce),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Tamarind paste", 1, .tbsp, .pantry),
                Ingredient("Dried chili flakes", 1, .tsp, .spices),
                Ingredient("Toasted rice powder", 1, .tsp, .grains),
                Ingredient("Lettuce, cucumber & herbs", 150, .g, .produce)
            ],
            instructions: [
                "Marinate the chicken with pounded garlic, coriander root, pepper and half the fish sauce.",
                "Grill or air-fry at 200 °C for 18–20 minutes until charred.",
                "Mix tamarind, remaining fish sauce, lime, chili flakes and toasted rice powder for the jaew sauce.",
                "Serve with sticky rice and fresh vegetables."
            ],
            tags: ["Thai", "Isaan", "Meal Prep"],
            symbol: "flame.fill"
        ),
        Meal(
            id: "d_turkey_meatball_spaghetti",
            name: "Turkey Meatballs & Wholewheat Spaghetti",
            type: .dinner,
            summary: "Herby turkey meatballs simmered in marinara over wholewheat spaghetti.",
            protein: 53, carbs: 55, fat: 20,
            cookingMinutes: 35,
            ingredients: [
                Ingredient("Lean turkey mince", 180, .g, .protein),
                Ingredient("Wholewheat spaghetti (dry)", 65, .g, .grains),
                Ingredient("Marinara sauce", 150, .g, .pantry),
                Ingredient("Parmesan, grated", 10, .g, .dairyEggs),
                Ingredient("Egg white", 1, .piece, .dairyEggs),
                Ingredient("Garlic", 2, .clove, .produce),
                Ingredient("Olive oil", 1, .tsp, .pantry),
                Ingredient("Italian herbs", 1, .tsp, .spices),
                Ingredient("Side salad", 80, .g, .produce)
            ],
            instructions: [
                "Mix the turkey with egg white, grated garlic, herbs, salt and pepper; roll into 10 meatballs.",
                "Brown the meatballs in the oil, then add the marinara and simmer 12 minutes.",
                "Cook the spaghetti until al dente.",
                "Serve meatballs and sauce over spaghetti with parmesan and a side salad."
            ],
            tags: ["Comfort", "Meal Prep"],
            symbol: "fork.knife"
        ),
        Meal(
            id: "d_pla_neung_manao",
            name: "Steamed Sea Bass with Lime & Chili",
            type: .dinner,
            summary: "Pla kapong neung manao — sea bass steamed in a zesty lime-garlic-chili broth.",
            protein: 52, carbs: 56, fat: 20,
            cookingMinutes: 25,
            ingredients: [
                Ingredient("Sea bass fillet", 240, .g, .protein),
                Ingredient("Cooked jasmine rice", 170, .g, .grains),
                Ingredient("Garlic", 4, .clove, .produce),
                Ingredient("Bird's eye chili", 3, .piece, .produce),
                Ingredient("Lime juice", 3, .tbsp, .produce),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Chicken stock", 100, .ml, .pantry),
                Ingredient("Morning glory (water spinach)", 150, .g, .produce),
                Ingredient("Rice bran oil", 1, .tbsp, .pantry)
            ],
            instructions: [
                "Steam the sea bass for 8–10 minutes until opaque.",
                "Heat the stock with chopped garlic, chili, lime juice and fish sauce (do not boil the lime).",
                "Pour the sauce over the fish.",
                "Stir-fry the morning glory with garlic in the oil for 1 minute.",
                "Serve with rice."
            ],
            tags: ["Thai", "Seafood", "Low Fat"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "d_chicken_fajitas",
            name: "Chicken Fajitas",
            type: .dinner,
            summary: "Sizzling spiced chicken and peppers in warm tortillas with yogurt, salsa and avocado.",
            protein: 55, carbs: 53, fat: 20,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Chicken breast, strips", 190, .g, .protein),
                Ingredient("Small wholewheat tortillas", 2, .piece, .grains),
                Ingredient("Mixed bell peppers", 150, .g, .produce),
                Ingredient("Onion", 60, .g, .produce),
                Ingredient("Greek yogurt (0%)", 60, .g, .dairyEggs),
                Ingredient("Light cheddar, grated", 15, .g, .dairyEggs),
                Ingredient("Avocado", 30, .g, .produce),
                Ingredient("Tomato salsa", 50, .g, .pantry),
                Ingredient("Fajita seasoning", 2, .tsp, .spices),
                Ingredient("Olive oil", 1, .tsp, .pantry)
            ],
            instructions: [
                "Toss the chicken with fajita seasoning.",
                "Stir-fry the peppers and onion in hot oil until charred; remove.",
                "Cook the chicken 5–6 minutes, then return the vegetables.",
                "Warm the tortillas and fill with chicken, vegetables, yogurt, salsa, cheese and avocado."
            ],
            tags: ["Quick", "Family"],
            symbol: "flame.fill"
        ),
        Meal(
            id: "d_pork_tenderloin_potatoes",
            name: "Herb Pork Tenderloin & Baby Potatoes",
            type: .dinner,
            summary: "Juicy herb-crusted pork tenderloin with roasted baby potatoes and green salad.",
            protein: 54, carbs: 54, fat: 20,
            cookingMinutes: 35,
            ingredients: [
                Ingredient("Pork tenderloin", 200, .g, .protein),
                Ingredient("Baby potatoes", 300, .g, .produce),
                Ingredient("Mixed salad leaves", 80, .g, .produce),
                Ingredient("Cherry tomatoes", 80, .g, .produce),
                Ingredient("Olive oil", 1, .tbsp, .pantry),
                Ingredient("Dijon mustard", 1, .tsp, .spices),
                Ingredient("Thyme, rosemary & garlic", 1, .tsp, .spices)
            ],
            instructions: [
                "Halve the potatoes, toss with half the oil and roast at 210 °C for 30 minutes.",
                "Rub the pork with mustard, herbs, salt and pepper.",
                "Sear on all sides, then roast 15 minutes until 63 °C inside; rest 5 minutes.",
                "Slice and serve with potatoes and salad dressed with the remaining oil."
            ],
            tags: ["Gluten-Free", "Meal Prep"],
            symbol: "oven.fill"
        ),
        Meal(
            id: "d_kai_palo",
            name: "Five-Spice Egg & Pork Stew (Kai Palo)",
            type: .dinner,
            summary: "Thai-Chinese braised eggs and lean pork in a gentle five-spice broth with rice.",
            protein: 51, carbs: 57, fat: 20,
            cookingMinutes: 45,
            ingredients: [
                Ingredient("Lean pork shoulder, trimmed", 150, .g, .protein),
                Ingredient("Whole eggs", 2, .piece, .dairyEggs),
                Ingredient("Egg whites, boiled", 2, .piece, .dairyEggs),
                Ingredient("Cooked jasmine rice", 180, .g, .grains),
                Ingredient("Five-spice powder", 1, .tsp, .spices),
                Ingredient("Garlic & coriander root", 15, .g, .produce),
                Ingredient("Oyster sauce", 1, .tbsp, .spices),
                Ingredient("Palm sugar", 1, .tsp, .pantry),
                Ingredient("Bok choy", 120, .g, .produce)
            ],
            instructions: [
                "Boil the eggs for 8 minutes and peel.",
                "Fry the pounded garlic and coriander root, add the palm sugar and caramelise lightly.",
                "Add 600 ml water, five-spice, oyster sauce and pork; simmer 30 minutes.",
                "Add the eggs and bok choy for the last 10 minutes.",
                "Serve with jasmine rice."
            ],
            tags: ["Thai", "Comfort", "Meal Prep"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "d_kuay_teow_nuea",
            name: "Lean Beef Noodle Soup (Kuay Teow Nuea)",
            type: .dinner,
            summary: "Clear spiced beef broth with rice noodles, lean beef slices and greens.",
            protein: 53, carbs: 55, fat: 20,
            cookingMinutes: 30,
            ingredients: [
                Ingredient("Lean beef, thinly sliced", 180, .g, .protein),
                Ingredient("Rice noodles (dry)", 65, .g, .grains),
                Ingredient("Beef stock (low sodium)", 600, .ml, .pantry),
                Ingredient("Star anise & cinnamon stick", 1, .piece, .spices),
                Ingredient("Bok choy or Chinese kale", 120, .g, .produce),
                Ingredient("Garlic oil", 1, .tbsp, .pantry),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Spring onion & coriander", 15, .g, .produce)
            ],
            instructions: [
                "Simmer the stock with star anise and cinnamon for 15 minutes.",
                "Soak the noodles in warm water 10 minutes, then blanch 30 seconds.",
                "Blanch the greens, then dip the beef slices in the simmering broth until just cooked.",
                "Assemble noodles, greens and beef; ladle over the broth, season with fish sauce and garlic oil, top with herbs."
            ],
            tags: ["Thai", "Comfort"],
            symbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        Meal(
            id: "d_cashew_chicken",
            name: "Cashew Chicken (Gai Pad Med Mamuang)",
            type: .dinner,
            summary: "Classic Thai stir-fry of chicken, toasted cashews, onion and dried chili with rice.",
            protein: 54, carbs: 54, fat: 20,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Chicken breast, cubed", 200, .g, .protein),
                Ingredient("Cashew nuts", 20, .g, .pantry),
                Ingredient("Cooked jasmine rice", 150, .g, .grains),
                Ingredient("Onion", 60, .g, .produce),
                Ingredient("Red bell pepper", 60, .g, .produce),
                Ingredient("Dried red chili", 3, .piece, .spices),
                Ingredient("Oyster sauce", 1, .tbsp, .spices),
                Ingredient("Spring onion", 15, .g, .produce),
                Ingredient("Rice bran oil", 1, .tsp, .pantry)
            ],
            instructions: [
                "Dry-toast the cashews and dried chili until golden; set aside.",
                "Stir-fry the chicken in the oil until browned.",
                "Add onion and pepper and cook 2 minutes.",
                "Add oyster sauce and a splash of water, toss in the cashews, chili and spring onion. Serve with rice."
            ],
            tags: ["Thai", "Quick"],
            symbol: "frying.pan.fill"
        ),
        Meal(
            id: "d_cod_quinoa",
            name: "Lemon Herb Cod with Quinoa & Roasted Veg",
            type: .dinner,
            summary: "Flaky baked cod on herby quinoa with roasted zucchini, peppers and feta.",
            protein: 52, carbs: 56, fat: 20,
            cookingMinutes: 30,
            ingredients: [
                Ingredient("Cod fillet", 230, .g, .protein),
                Ingredient("Cooked quinoa", 200, .g, .grains),
                Ingredient("Zucchini", 120, .g, .produce),
                Ingredient("Red bell pepper", 80, .g, .produce),
                Ingredient("Feta, crumbled", 20, .g, .dairyEggs),
                Ingredient("Olive oil", 1, .tbsp, .pantry),
                Ingredient("Lemon", 0.5, .piece, .produce),
                Ingredient("Parsley", 5, .g, .spices)
            ],
            instructions: [
                "Roast the zucchini and pepper with half the oil at 210 °C for 20 minutes.",
                "Season the cod with lemon zest, salt and pepper; bake on the same tray for the last 12 minutes.",
                "Toss the quinoa with lemon juice, parsley and the remaining oil.",
                "Serve the cod over quinoa with the vegetables and feta."
            ],
            tags: ["Seafood", "Gluten-Free"],
            symbol: "fish.fill"
        ),
        Meal(
            id: "d_yum_nua",
            name: "Thai Grilled Beef Salad (Yum Nua)",
            type: .dinner,
            summary: "Seared lean beef tossed with tomato, cucumber, red onion, lime and chili, plus rice.",
            protein: 53, carbs: 55, fat: 20,
            cookingMinutes: 20,
            ingredients: [
                Ingredient("Lean beef steak", 190, .g, .protein),
                Ingredient("Cooked jasmine rice", 170, .g, .grains),
                Ingredient("Tomato", 100, .g, .produce),
                Ingredient("Cucumber", 100, .g, .produce),
                Ingredient("Red onion", 40, .g, .produce),
                Ingredient("Lime juice", 2, .tbsp, .produce),
                Ingredient("Fish sauce", 1, .tbsp, .spices),
                Ingredient("Bird's eye chili", 2, .piece, .produce),
                Ingredient("Coriander & spring onion", 15, .g, .produce),
                Ingredient("Rice bran oil", 1, .tsp, .pantry)
            ],
            instructions: [
                "Rub the steak with the oil and pepper; sear 3 minutes per side and rest 5 minutes.",
                "Mix lime juice, fish sauce, chili and a pinch of sugar.",
                "Slice the beef thinly and toss with vegetables, herbs and dressing.",
                "Serve with jasmine rice."
            ],
            tags: ["Thai", "Iron-Rich", "Spicy"],
            symbol: "leaf.fill"
        )
    ]
}
