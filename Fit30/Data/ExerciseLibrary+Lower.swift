//
//  ExerciseLibrary+Lower.swift
//  Fit30
//
//  Knee-friendly lower body: hip-dominant movements, shallow box squats
//  that stop at bench height, and rehab-style quad work without deep flexion.
//

import Foundation

extension ExerciseLibrary {
    static let legs: [Exercise] = [
        Exercise(
            id: "db_rdl",
            name: "Dumbbell Romanian Deadlift",
            primaryMuscle: .hamstrings,
            secondaryMuscles: [.glutes, .back],
            equipment: [.dumbbells],
            difficulty: .intermediate,
            kneeStress: .low,
            baseWeight: WeightRange(15, 20),
            met: 5.0,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Stand hip-width apart holding the dumbbells in front of your thighs.",
                "Unlock (soften) the knees and keep that angle fixed for the whole set.",
                "Push your hips back and slide the dumbbells down your thighs until you feel a strong hamstring stretch (usually mid-shin).",
                "Squeeze your glutes to drive the hips forward and stand tall."
            ],
            tips: ["Think 'hips back', not 'chest down'.", "Keep the dumbbells touching your legs."],
            commonMistakes: ["Rounding the lower back.", "Bending the knees into a squat.", "Hyperextending at the top."],
            safetyNotes: ["A hip hinge keeps the knee nearly still — one of the safest strength moves for knee injuries."],
            kneeAlternativeID: "glute_bridge"
        ),
        Exercise(
            id: "goblet_box_squat",
            name: "Goblet Box Squat to Bench",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.glutes, .core],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            kneeStress: .moderate,
            baseWeight: WeightRange(15, 20, perHand: false),
            met: 5.0,
            symbol: "figure.cross.training",
            instructions: [
                "Stand in front of the flat bench, feet shoulder-width, holding one dumbbell vertically at your chest.",
                "Sit your hips back and down until you lightly touch the bench — the bench sets a safe, above-parallel depth.",
                "Keep your shins as vertical as is comfortable and knees tracking over your toes.",
                "Drive through your whole foot to stand up without bouncing off the bench."
            ],
            tips: ["Stack folded mats on the bench to make it higher if needed.", "Control the descent for 3 seconds."],
            commonMistakes: ["Plopping onto the bench.", "Knees caving inward.", "Rising onto the toes."],
            safetyNotes: [
                "Never squat below the bench height.",
                "If you feel knee pain, stop and switch to the Dumbbell Glute Bridge."
            ],
            kneeAlternativeID: "glute_bridge"
        ),
        Exercise(
            id: "bench_hip_thrust",
            name: "Dumbbell Hip Thrust",
            primaryMuscle: .glutes,
            secondaryMuscles: [.hamstrings],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            kneeStress: .low,
            baseWeight: WeightRange(20, 25, perHand: false),
            met: 4.5,
            symbol: "figure.cross.training",
            instructions: [
                "Sit on the floor with your upper back against the long side of the bench and a dumbbell on your hips.",
                "Plant your feet so your shins are vertical at the top of the movement.",
                "Drive through your heels and lift your hips until your body is flat from shoulders to knees.",
                "Squeeze your glutes for one second, then lower."
            ],
            tips: ["Tuck your chin and look forward, not at the ceiling.", "Use the yoga mat under the dumbbell for comfort."],
            commonMistakes: ["Arching the lower back at the top.", "Pushing through the toes."],
            safetyNotes: ["Knees stay at ~90° and are not loaded — a great quad-sparing glute builder."],
            kneeAlternativeID: "glute_bridge"
        ),
        Exercise(
            id: "glute_bridge",
            name: "Dumbbell Glute Bridge",
            primaryMuscle: .glutes,
            secondaryMuscles: [.hamstrings, .core],
            equipment: [.dumbbells, .yogaMat],
            difficulty: .beginner,
            kneeStress: .low,
            baseWeight: WeightRange(15, 20, perHand: false),
            met: 4.0,
            symbol: "figure.core.training",
            instructions: [
                "Lie on your back on the mat, knees bent, feet flat and hip-width apart.",
                "Rest one dumbbell across your hip bones and hold it steady.",
                "Press through your heels to lift your hips until your body forms a straight line.",
                "Pause and lower slowly."
            ],
            tips: ["Move your feet further away if you feel it in the front of the knee."],
            commonMistakes: ["Lifting with the lower back.", "Letting the knees fall in or out."],
            safetyNotes: ["Primary knee-friendly alternative for all squat and hinge movements."]
        ),
        Exercise(
            id: "single_leg_rdl",
            name: "Supported Single-Leg RDL",
            primaryMuscle: .hamstrings,
            secondaryMuscles: [.glutes, .core],
            equipment: [.dumbbells, .adjustableBench],
            difficulty: .intermediate,
            kneeStress: .low,
            isUnilateral: true,
            baseWeight: WeightRange(8, 12, perHand: false),
            met: 4.0,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Hold a dumbbell in one hand and rest the other hand on the bench for balance.",
                "Soften the standing knee and hinge forward while the free leg extends behind you.",
                "Lower until your torso is nearly parallel to the floor, then return by squeezing the glute.",
                "Complete all reps on one leg, then switch."
            ],
            tips: ["Keep your hips square — point the back toes at the floor."],
            commonMistakes: ["Opening the hips toward the ceiling.", "Locking the standing knee."],
            safetyNotes: ["Use the injured leg as the standing leg only if it is pain-free; otherwise do the two-leg RDL."],
            kneeAlternativeID: "db_rdl"
        ),
        Exercise(
            id: "straight_leg_raise",
            name: "Straight Leg Raise",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.core],
            equipment: [.yogaMat],
            difficulty: .beginner,
            isUnilateral: true,
            met: 2.8,
            symbol: "figure.core.training",
            instructions: [
                "Lie on your back with one knee bent and the other leg straight.",
                "Tighten the thigh muscle of the straight leg to lock the knee.",
                "Lift the straight leg to the height of the bent knee, hold 2 seconds, then lower slowly.",
                "Finish all reps, then switch legs."
            ],
            tips: ["Keep the quad tight the whole time — that's the point of the exercise."],
            commonMistakes: ["Letting the knee bend as you lift.", "Arching the lower back."],
            safetyNotes: ["A classic knee-rehab exercise that strengthens the quads without bending the knee."]
        ),
        Exercise(
            id: "side_lying_abduction",
            name: "Side-Lying Hip Abduction",
            primaryMuscle: .glutes,
            equipment: [.yogaMat],
            difficulty: .beginner,
            isUnilateral: true,
            met: 2.8,
            symbol: "figure.core.training",
            instructions: [
                "Lie on your side on the mat with legs stacked and straight.",
                "Lift the top leg to about 45°, leading with the heel and keeping toes pointed forward.",
                "Lower slowly. Complete all reps, then switch sides."
            ],
            tips: ["Keep your top hip slightly rolled forward."],
            commonMistakes: ["Rolling backward and using the hip flexors.", "Swinging the leg."],
            safetyNotes: ["Strong glute medius muscles keep the knee aligned during daily activities."]
        ),
        Exercise(
            id: "standing_calf_raise",
            name: "Standing Dumbbell Calf Raise",
            primaryMuscle: .calves,
            equipment: [.dumbbells],
            difficulty: .beginner,
            kneeStress: .low,
            baseWeight: WeightRange(15, 20),
            met: 3.5,
            symbol: "figure.walk",
            instructions: [
                "Stand tall holding dumbbells at your sides, feet hip-width apart.",
                "Rise onto the balls of your feet as high as possible.",
                "Pause for one second, then lower slowly."
            ],
            tips: ["Hold onto a wall with one hand if you need balance (drop one dumbbell)."],
            commonMistakes: ["Bouncing.", "Bending the knees to cheat."],
            safetyNotes: ["Switch to the seated version if standing aggravates the knee."],
            kneeAlternativeID: "seated_calf_raise"
        ),
        Exercise(
            id: "seated_calf_raise",
            name: "Seated Dumbbell Calf Raise",
            primaryMuscle: .calves,
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            baseWeight: WeightRange(15, 20),
            met: 2.8,
            symbol: "figure.seated.side",
            instructions: [
                "Sit on the bench with feet flat and dumbbells resting on your lower thighs (not on the kneecaps).",
                "Raise your heels as high as possible.",
                "Pause and lower slowly."
            ],
            tips: ["Place the balls of your feet on a book or plate for more range."],
            commonMistakes: ["Moving too fast.", "Resting the dumbbells on the kneecaps."],
            safetyNotes: ["Seated and knee-friendly."]
        )
    ]
}
