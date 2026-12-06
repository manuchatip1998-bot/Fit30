//
//  ExerciseLibrary+Conditioning.swift
//  Fit30
//
//  Low-impact cardio, core and recovery work. No jumping, no burpees,
//  no running on hard surfaces.
//

import Foundation

extension ExerciseLibrary {
    static let conditioning: [Exercise] = [
        Exercise(
            id: "brisk_walk",
            name: "Brisk Walk (Incline if Available)",
            primaryMuscle: .cardio,
            secondaryMuscles: [.calves, .glutes],
            kind: .cardio,
            equipment: [.bodyweight],
            difficulty: .beginner,
            kneeStress: .low,
            met: 4.3,
            symbol: "figure.walk.motion",
            instructions: [
                "Walk at a pace where you can talk but not sing (about 5.5–6.5 km/h).",
                "Swing your arms and take short, quick steps.",
                "If using a treadmill, a 3–6% incline burns more without impact."
            ],
            tips: ["Wear cushioned shoes and walk on flat, even surfaces.", "Split into two 15–20 min walks if needed."],
            commonMistakes: ["Over-striding (landing far in front of the body).", "Holding the treadmill rails."],
            safetyNotes: ["Walking is the safest cardio for knees. Avoid steep downhill walking if the knee hurts."],
            kneeAlternativeID: "seated_boxing"
        ),
        Exercise(
            id: "easy_walk",
            name: "Easy Recovery Walk",
            primaryMuscle: .cardio,
            kind: .cardio,
            equipment: [.bodyweight],
            difficulty: .beginner,
            kneeStress: .low,
            met: 3.0,
            symbol: "figure.walk",
            instructions: [
                "Walk at a relaxed, conversational pace.",
                "Breathe through your nose and keep your shoulders loose.",
                "Finish with a few deep breaths."
            ],
            tips: ["Great time to get sunlight and reach your step goal."],
            commonMistakes: ["Turning recovery into a hard session."],
            safetyNotes: ["Keep it pain-free; shorten the walk if the knee is sore."],
            kneeAlternativeID: "seated_boxing"
        ),
        Exercise(
            id: "shadow_boxing",
            name: "Low-Impact Shadow Boxing",
            primaryMuscle: .cardio,
            secondaryMuscles: [.shoulders, .core],
            kind: .timed,
            equipment: [.bodyweight],
            difficulty: .beginner,
            kneeStress: .low,
            met: 5.5,
            symbol: "figure.boxing",
            instructions: [
                "Stand in a staggered stance with soft knees and hands up by your chin.",
                "Throw continuous jabs, crosses, hooks and uppercuts while rotating through the hips.",
                "Keep both feet on the floor — shift your weight instead of bouncing or hopping."
            ],
            tips: ["Exhale sharply with every punch.", "Hold 1–2 kg dumbbells only if your shoulders are healthy."],
            commonMistakes: ["Bouncing on the toes.", "Locking the elbows on punches."],
            safetyNotes: ["No jumping or footwork drills — feet stay planted."],
            kneeAlternativeID: "seated_boxing"
        ),
        Exercise(
            id: "seated_boxing",
            name: "Seated Shadow Boxing",
            primaryMuscle: .cardio,
            secondaryMuscles: [.shoulders, .core],
            kind: .timed,
            equipment: [.adjustableBench],
            difficulty: .beginner,
            met: 3.5,
            symbol: "figure.boxing",
            instructions: [
                "Sit tall on the bench with feet flat.",
                "Punch continuously in combinations, rotating your upper body.",
                "Keep your core braced throughout."
            ],
            tips: ["Speed up for 10 seconds, then return to a steady pace."],
            commonMistakes: ["Slouching.", "Holding your breath."],
            safetyNotes: ["Zero knee load — use on painful days."]
        ),
        Exercise(
            id: "farmers_carry",
            name: "Farmer's Carry",
            primaryMuscle: .forearms,
            secondaryMuscles: [.core, .shoulders, .fullBody],
            kind: .timed,
            equipment: [.dumbbells],
            difficulty: .beginner,
            kneeStress: .low,
            baseWeight: WeightRange(20, 22.5),
            met: 6.0,
            symbol: "figure.walk",
            instructions: [
                "Pick up the dumbbells with a hip hinge (like an RDL), not a deep squat.",
                "Stand tall, shoulders down and back.",
                "Walk with short, controlled steps for the set time.",
                "Hinge to set the dumbbells down."
            ],
            tips: ["Squeeze the handles as hard as you can.", "Imagine balancing a book on your head."],
            commonMistakes: ["Leaning to one side.", "Shrugging the shoulders."],
            safetyNotes: ["Walk on a flat floor. If walking hurts the knee, do the static hold instead."],
            kneeAlternativeID: "farmers_hold"
        ),
        Exercise(
            id: "farmers_hold",
            name: "Static Farmer's Hold",
            primaryMuscle: .forearms,
            secondaryMuscles: [.core, .shoulders],
            kind: .timed,
            equipment: [.dumbbells],
            difficulty: .beginner,
            kneeStress: .low,
            baseWeight: WeightRange(20, 22.5),
            met: 4.0,
            symbol: "figure.stand",
            instructions: [
                "Hinge to pick up the dumbbells and stand tall with soft knees.",
                "Hold them at your sides for the set time while bracing your core.",
                "Hinge to set them down."
            ],
            tips: ["Breathe slowly and steadily."],
            commonMistakes: ["Letting the shoulders round forward."],
            safetyNotes: ["Shift weight evenly between both legs."]
        ),
        Exercise(
            id: "dead_bug",
            name: "Dead Bug",
            primaryMuscle: .core,
            kind: .strength,
            equipment: [.yogaMat],
            difficulty: .beginner,
            met: 3.0,
            symbol: "figure.core.training",
            instructions: [
                "Lie on your back with arms pointing to the ceiling and knees bent at 90° above your hips.",
                "Press your lower back into the mat.",
                "Slowly extend the opposite arm and leg toward the floor, then return. Alternate sides — one rep = both sides."
            ],
            tips: ["Exhale fully as you extend.", "Move slowly — 3 seconds out, 3 seconds back."],
            commonMistakes: ["Lower back lifting off the mat.", "Moving too fast."],
            safetyNotes: ["If extending the leg bothers the knee, extend only the arms."]
        ),
        Exercise(
            id: "forearm_plank",
            name: "Forearm Plank",
            primaryMuscle: .core,
            secondaryMuscles: [.shoulders],
            kind: .timed,
            equipment: [.yogaMat],
            difficulty: .beginner,
            met: 3.8,
            symbol: "figure.core.training",
            instructions: [
                "Place your forearms on the mat, elbows under your shoulders.",
                "Step your feet back so you are on your toes with legs straight — knees off the floor.",
                "Squeeze glutes and abs to hold a straight line from head to heels."
            ],
            tips: ["Pull your elbows toward your toes (without moving them) to engage the abs."],
            commonMistakes: ["Hips sagging.", "Hips piking too high.", "Holding the breath."],
            safetyNotes: ["Do not drop to the knees — shorten the hold instead."],
            kneeAlternativeID: "dead_bug"
        )
    ]

    static let mobility: [Exercise] = [
        Exercise(
            id: "cat_cow_seated",
            name: "Seated Cat-Cow",
            primaryMuscle: .mobility,
            secondaryMuscles: [.back],
            kind: .mobility,
            equipment: [.adjustableBench],
            difficulty: .beginner,
            met: 2.3,
            symbol: "figure.mind.and.body",
            instructions: [
                "Sit on the bench with hands on your knees.",
                "Inhale: lift your chest and arch your upper back (cow).",
                "Exhale: round your spine and tuck your chin (cat)."
            ],
            tips: ["Move with your breath."],
            commonMistakes: ["Moving only the neck."],
            safetyNotes: ["Seated version avoids kneeling on the injured knee."]
        ),
        Exercise(
            id: "open_book",
            name: "Side-Lying Open Book",
            primaryMuscle: .mobility,
            secondaryMuscles: [.back, .chest],
            kind: .mobility,
            equipment: [.yogaMat],
            difficulty: .beginner,
            isUnilateral: true,
            met: 2.3,
            symbol: "figure.flexibility",
            instructions: [
                "Lie on your side with knees bent and stacked, arms straight in front of you.",
                "Open the top arm across your body like opening a book, following your hand with your eyes.",
                "Pause for a breath, then close. Complete reps, then switch sides."
            ],
            tips: ["Keep the knees together to rotate through the upper back."],
            commonMistakes: ["Letting the knees separate."],
            safetyNotes: ["Place a pillow between the knees for comfort."]
        ),
        Exercise(
            id: "figure4_stretch",
            name: "Supine Figure-4 Glute Stretch",
            primaryMuscle: .mobility,
            secondaryMuscles: [.glutes],
            kind: .mobility,
            equipment: [.yogaMat],
            difficulty: .beginner,
            isUnilateral: true,
            met: 2.3,
            symbol: "figure.flexibility",
            instructions: [
                "Lie on your back with both knees bent.",
                "Cross one ankle over the opposite thigh.",
                "Gently pull the bottom thigh toward your chest until you feel a stretch in the glute. Hold, then switch."
            ],
            tips: ["Flex the top foot to protect the knee."],
            commonMistakes: ["Pulling so hard the hips lift."],
            safetyNotes: ["Any knee discomfort: push the top knee away gently instead of pulling."]
        ),
        Exercise(
            id: "towel_hamstring_stretch",
            name: "Lying Hamstring Stretch with Towel",
            primaryMuscle: .mobility,
            secondaryMuscles: [.hamstrings],
            kind: .mobility,
            equipment: [.yogaMat],
            difficulty: .beginner,
            isUnilateral: true,
            met: 2.3,
            symbol: "figure.flexibility",
            instructions: [
                "Lie on your back and loop a towel around one foot.",
                "Keep the leg nearly straight and raise it until you feel a stretch behind the thigh.",
                "Hold, breathing slowly, then switch legs."
            ],
            tips: ["Keep the opposite leg flat or bent — whichever is comfortable."],
            commonMistakes: ["Locking the knee hard.", "Bouncing."],
            safetyNotes: ["Stretch to mild tension only."]
        ),
        Exercise(
            id: "standing_hip_flexor_stretch",
            name: "Standing Hip Flexor Stretch",
            primaryMuscle: .mobility,
            secondaryMuscles: [.quadriceps],
            kind: .mobility,
            equipment: [.bodyweight],
            difficulty: .beginner,
            kneeStress: .low,
            isUnilateral: true,
            met: 2.3,
            symbol: "figure.cooldown",
            instructions: [
                "Stand in a staggered stance holding the bench or a wall.",
                "Tuck your pelvis under and gently push your hips forward until you feel a stretch at the front of the back hip.",
                "Hold, then switch sides."
            ],
            tips: ["Squeeze the glute of the back leg to deepen the stretch."],
            commonMistakes: ["Arching the lower back."],
            safetyNotes: ["Standing version replaces the kneeling stretch to protect the knee."]
        ),
        Exercise(
            id: "heel_slides",
            name: "Heel Slides",
            primaryMuscle: .mobility,
            secondaryMuscles: [.hamstrings, .quadriceps],
            kind: .mobility,
            equipment: [.yogaMat],
            difficulty: .beginner,
            isUnilateral: true,
            met: 2.0,
            symbol: "figure.flexibility",
            instructions: [
                "Lie on your back with legs straight.",
                "Slowly slide one heel toward your buttock, bending the knee only within a pain-free range.",
                "Slide back to straight. Complete reps, then switch."
            ],
            tips: ["Put a towel under the heel so it glides easily."],
            commonMistakes: ["Forcing past discomfort."],
            safetyNotes: ["Gentle knee mobility — stop before any pain."]
        ),
        Exercise(
            id: "box_breathing",
            name: "Box Breathing",
            primaryMuscle: .mobility,
            kind: .mobility,
            equipment: [.yogaMat],
            difficulty: .beginner,
            met: 1.3,
            symbol: "wind",
            instructions: [
                "Lie or sit comfortably.",
                "Inhale through the nose for 4 seconds, hold 4 seconds, exhale 4 seconds, hold 4 seconds.",
                "Repeat for the full time."
            ],
            tips: ["Great before bed to improve sleep quality."],
            commonMistakes: ["Forcing the breath."],
            safetyNotes: ["Stop if you feel light-headed."]
        )
    ]
}
