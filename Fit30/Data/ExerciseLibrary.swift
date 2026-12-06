//
//  ExerciseLibrary.swift
//  Fit30
//
//  Every exercise Fit30 can program. All entries are low-impact:
//  no jumping, no burpees, no deep squats, no kneeling on the injured knee.
//  Equipment: adjustable bench, dumbbells, pull-up bar, yoga mat.
//

import Foundation

enum ExerciseLibrary {
    static let all: [Exercise] = push + pull + legs + conditioning + mobility

    private static let index: [String: Exercise] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func exercise(id: String) -> Exercise? { index[id] }

    static func exercises(for muscle: MuscleGroup) -> [Exercise] {
        all.filter { $0.primaryMuscle == muscle }
    }

    // MARK: - Push

    static let push: [Exercise] = [
        Exercise(
            id: "db_bench_press",
            name: "Dumbbell Bench Press",
            primaryMuscle: .chest,
            secondaryMuscles: [.triceps, .shoulders],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .intermediate,
            baseWeight: WeightRange(12, 15),
            met: 5.0,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Sit on the flat bench with the dumbbells on your thighs, then lie back and bring them over your chest.",
                "Plant your feet flat, knees at about 90°, and pull your shoulder blades back and down.",
                "Lower the dumbbells for 2–3 seconds until they are level with your chest, elbows ~45° from your body.",
                "Press up and slightly in until your arms are straight without locking hard. Exhale on the way up."
            ],
            tips: ["Keep wrists stacked over elbows.", "Drive your upper back into the bench, not your hips off it."],
            commonMistakes: ["Flaring elbows to 90°.", "Bouncing the dumbbells off the chest.", "Lifting the hips off the bench."],
            safetyNotes: ["To finish, bring the dumbbells to your chest, then to your thighs and sit up — never drop them to the side."]
        ),
        Exercise(
            id: "db_floor_press",
            name: "Dumbbell Floor Press",
            primaryMuscle: .chest,
            secondaryMuscles: [.triceps],
            equipment: [.dumbbells, .yogaMat],
            difficulty: .beginner,
            baseWeight: WeightRange(12, 15),
            met: 4.5,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Lie on the mat with legs straight (or knees comfortably bent) and a dumbbell in each hand.",
                "Rest your upper arms on the floor, elbows ~45° from your torso.",
                "Press the dumbbells up over your chest, then lower until your triceps lightly touch the floor."
            ],
            tips: ["Pause one second on the floor to remove momentum."],
            commonMistakes: ["Slamming elbows into the floor.", "Pressing in a straight line over the face instead of the chest."],
            safetyNotes: ["Good shoulder-friendly option when the bench is unavailable."]
        ),
        Exercise(
            id: "incline_db_press",
            name: "Incline Dumbbell Press",
            primaryMuscle: .chest,
            secondaryMuscles: [.shoulders, .triceps],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .intermediate,
            baseWeight: WeightRange(10, 12.5),
            met: 5.0,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Set the bench to 30°. Sit back with dumbbells at shoulder level, palms forward.",
                "Keep your chest up and shoulder blades squeezed together.",
                "Press up over your upper chest, then lower slowly for 3 seconds."
            ],
            tips: ["A 30° incline targets the upper chest without turning it into a shoulder press."],
            commonMistakes: ["Setting the bench too steep (45°+).", "Losing tension at the top by clanking dumbbells."],
            safetyNotes: ["Keep feet flat and knees at a comfortable angle; no need to drive with the legs."]
        ),
        Exercise(
            id: "neutral_grip_press",
            name: "Neutral-Grip Dumbbell Press",
            primaryMuscle: .chest,
            secondaryMuscles: [.triceps, .shoulders],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            baseWeight: WeightRange(12, 15),
            met: 5.0,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Lie on the flat bench holding the dumbbells with palms facing each other.",
                "Keep elbows tucked close to your sides as you lower to mid-chest.",
                "Press straight up, keeping the dumbbells parallel."
            ],
            tips: ["The neutral grip is easier on the shoulders and builds triceps strength."],
            commonMistakes: ["Letting the dumbbells drift toward the face.", "Shortening the range of motion."],
            safetyNotes: ["Use a spotter or lighter weight if the last reps get shaky."]
        ),
        Exercise(
            id: "db_fly",
            name: "Flat Dumbbell Fly",
            primaryMuscle: .chest,
            secondaryMuscles: [.shoulders],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .intermediate,
            baseWeight: WeightRange(7.5, 10),
            weightIncrementKg: 1,
            met: 3.5,
            symbol: "figure.arms.open",
            instructions: [
                "Lie on the flat bench with dumbbells above your chest, palms facing and elbows softly bent.",
                "Open your arms in a wide arc until you feel a stretch across the chest.",
                "Squeeze the chest to bring the dumbbells back together as if hugging a tree."
            ],
            tips: ["Keep the elbow bend fixed throughout."],
            commonMistakes: ["Turning it into a press by bending the elbows more.", "Going too deep and straining the shoulder."],
            safetyNotes: ["Stop the stretch at chest level if you have any shoulder discomfort."]
        ),
        Exercise(
            id: "seated_db_shoulder_press",
            name: "Seated Dumbbell Shoulder Press",
            primaryMuscle: .shoulders,
            secondaryMuscles: [.triceps],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .intermediate,
            baseWeight: WeightRange(10, 12.5),
            met: 5.0,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Set the bench upright (80–90°). Sit tall with dumbbells at ear height, palms forward.",
                "Brace your core and keep your back against the pad.",
                "Press overhead until the arms are straight, then lower under control to ear height."
            ],
            tips: ["Exhale as you press; keep your ribs down."],
            commonMistakes: ["Arching the lower back off the bench.", "Pressing the dumbbells forward instead of straight up."],
            safetyNotes: ["Seated pressing keeps load off the knees completely."]
        ),
        Exercise(
            id: "seated_arnold_press",
            name: "Seated Arnold Press",
            primaryMuscle: .shoulders,
            secondaryMuscles: [.triceps],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .intermediate,
            baseWeight: WeightRange(8, 10),
            weightIncrementKg: 2,
            met: 5.0,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Sit upright with dumbbells in front of your shoulders, palms facing you.",
                "Press up while rotating your palms to face forward at the top.",
                "Reverse the rotation as you lower back to the start."
            ],
            tips: ["Move slowly — the rotation is where the front and side delts work together."],
            commonMistakes: ["Rushing the rotation.", "Leaning back to finish the press."],
            safetyNotes: ["Reduce the range if you feel pinching at the top."]
        ),
        Exercise(
            id: "db_lateral_raise",
            name: "Standing Lateral Raise",
            primaryMuscle: .shoulders,
            equipment: [.dumbbells],
            difficulty: .beginner,
            kneeStress: .low,
            baseWeight: WeightRange(5, 7),
            weightIncrementKg: 1,
            met: 3.5,
            symbol: "figure.arms.open",
            instructions: [
                "Stand tall with soft knees and the dumbbells at your sides.",
                "Raise the dumbbells out to the sides until they reach shoulder height, leading with the elbows.",
                "Lower slowly for 3 seconds."
            ],
            tips: ["Think about pushing the dumbbells out to the walls, not up to the ceiling."],
            commonMistakes: ["Swinging with the hips.", "Shrugging the traps.", "Going above shoulder height."],
            safetyNotes: ["If standing bothers your knee, do the seated version."],
            kneeAlternativeID: "seated_lateral_raise"
        ),
        Exercise(
            id: "seated_lateral_raise",
            name: "Seated Lateral Raise",
            primaryMuscle: .shoulders,
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            baseWeight: WeightRange(4, 6),
            weightIncrementKg: 1,
            met: 3.5,
            symbol: "figure.arms.open",
            instructions: [
                "Sit on the end of the bench with feet flat and dumbbells at your sides.",
                "Raise the dumbbells to shoulder height with a slight bend in the elbows.",
                "Pause, then lower slowly."
            ],
            tips: ["Sitting removes momentum, so use slightly lighter dumbbells."],
            commonMistakes: ["Leaning to one side.", "Rotating thumbs up into a front raise."],
            safetyNotes: ["Knee-friendly: no standing required."]
        ),
        Exercise(
            id: "db_overhead_triceps",
            name: "Seated Overhead Triceps Extension",
            primaryMuscle: .triceps,
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            baseWeight: WeightRange(12.5, 15, perHand: false),
            weightIncrementKg: 2.5,
            met: 3.5,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Sit upright and hold one dumbbell overhead with both hands cupping the top plate.",
                "Keep elbows pointing forward and lower the dumbbell behind your head.",
                "Extend the elbows to press back to the top."
            ],
            tips: ["Keep your upper arms close to your ears."],
            commonMistakes: ["Elbows flaring wide.", "Arching the lower back."],
            safetyNotes: ["Grip the dumbbell firmly — it travels behind your head."]
        ),
        Exercise(
            id: "db_skull_crusher",
            name: "Dumbbell Skull Crusher",
            primaryMuscle: .triceps,
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .intermediate,
            baseWeight: WeightRange(7.5, 10),
            weightIncrementKg: 1,
            met: 3.5,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Lie on the flat bench with dumbbells straight above your shoulders, palms facing each other.",
                "Bend only at the elbows to lower the dumbbells beside your head.",
                "Extend back to the top and squeeze the triceps."
            ],
            tips: ["Let the upper arms tilt slightly back to keep tension on the triceps."],
            commonMistakes: ["Moving the upper arms like a pullover.", "Lowering too fast."],
            safetyNotes: ["Start light — elbows dislike sudden heavy loading."]
        ),
        Exercise(
            id: "bench_dip",
            name: "Bench Dip",
            primaryMuscle: .triceps,
            secondaryMuscles: [.chest, .shoulders],
            equipment: [.adjustableBench],
            difficulty: .beginner,
            met: 3.8,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Sit on the edge of the bench, hands beside your hips, fingers forward.",
                "Walk your feet out so knees are bent at 90° and slide your hips off the bench.",
                "Bend the elbows to lower until upper arms are parallel to the floor, then press back up."
            ],
            tips: ["Keep your back close to the bench."],
            commonMistakes: ["Dipping too deep and straining the front of the shoulder.", "Straightening the legs too early."],
            safetyNotes: ["Keep knees bent at 90° with feet flat — do not straighten the legs if the knee is irritated."],
            kneeAlternativeID: "db_skull_crusher"
        ),
        Exercise(
            id: "push_up",
            name: "Push-Up",
            primaryMuscle: .chest,
            secondaryMuscles: [.triceps, .core],
            equipment: [.bodyweight, .yogaMat],
            difficulty: .intermediate,
            met: 3.8,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Start in a high plank on your toes, hands slightly wider than shoulders.",
                "Keep a straight line from head to heels and lower your chest toward the floor.",
                "Push the floor away to return to the top."
            ],
            tips: ["Squeeze glutes and brace your abs like a plank."],
            commonMistakes: ["Sagging hips.", "Flaring elbows straight out.", "Half reps."],
            safetyNotes: ["Do not switch to kneeling push-ups — use the incline push-up instead to protect the knee."],
            kneeAlternativeID: "incline_push_up"
        ),
        Exercise(
            id: "incline_push_up",
            name: "Incline Push-Up (Hands on Bench)",
            primaryMuscle: .chest,
            secondaryMuscles: [.triceps, .core],
            equipment: [.adjustableBench],
            difficulty: .beginner,
            met: 3.5,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Place your hands on the edge of the flat bench and walk your feet back into a straight plank.",
                "Lower your chest to the bench edge with elbows at ~45°.",
                "Press back up while keeping your body rigid."
            ],
            tips: ["The higher the hands, the easier it gets."],
            commonMistakes: ["Letting the hips pike up.", "Reaching the head forward instead of the chest."],
            safetyNotes: ["Knees stay straight and off the floor — no kneeling."]
        )
    ]

    // MARK: - Pull

    static let pull: [Exercise] = [
        Exercise(
            id: "negative_pullup",
            name: "Negative Pull-Up",
            primaryMuscle: .back,
            secondaryMuscles: [.biceps, .forearms],
            equipment: [.pullUpBar, .adjustableBench],
            difficulty: .intermediate,
            kneeStress: .low,
            met: 5.0,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Place the bench under the bar. Step up (never jump) and grip the bar overhand, slightly wider than shoulders.",
                "Step off so your chin is above the bar with elbows fully bent.",
                "Lower yourself as slowly as possible — aim for 4–5 seconds — until your arms are straight.",
                "Step back onto the bench carefully and repeat."
            ],
            tips: ["Pull your shoulder blades down before you start lowering.", "Once you can do 8 slow negatives, try a full pull-up."],
            commonMistakes: ["Dropping quickly at the bottom.", "Jumping up to the bar."],
            safetyNotes: ["Never jump up or drop down from the bar — step on and off the bench to protect the knee."],
            kneeAlternativeID: "db_pullover"
        ),
        Exercise(
            id: "negative_chinup",
            name: "Negative Chin-Up",
            primaryMuscle: .back,
            secondaryMuscles: [.biceps],
            equipment: [.pullUpBar, .adjustableBench],
            difficulty: .intermediate,
            kneeStress: .low,
            met: 5.0,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Stand on the bench under the bar and grip it underhand, shoulder-width apart.",
                "Start with your chin over the bar and elbows bent.",
                "Lower for 4–5 seconds until your arms are straight, then step back onto the bench."
            ],
            tips: ["Underhand grip recruits more biceps — great for arm growth."],
            commonMistakes: ["Letting the shoulders shrug up at the bottom.", "Swinging the legs."],
            safetyNotes: ["Step, don't jump. Keep the bench close so you never land on the floor."],
            kneeAlternativeID: "chest_supported_row"
        ),
        Exercise(
            id: "one_arm_db_row",
            name: "One-Arm Dumbbell Row",
            primaryMuscle: .back,
            secondaryMuscles: [.biceps, .shoulders],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            kneeStress: .low,
            isUnilateral: true,
            baseWeight: WeightRange(17.5, 22.5, perHand: false),
            met: 5.0,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Place one hand on the bench and step back into a staggered stance — do not kneel on the bench.",
                "Hinge forward with a flat back, dumbbell hanging under your shoulder.",
                "Row the dumbbell toward your hip, squeezing the shoulder blade back.",
                "Lower until the arm is straight. Complete all reps, then switch sides."
            ],
            tips: ["Pull with the elbow, not the hand.", "Keep your hips square to the floor."],
            commonMistakes: ["Twisting the torso to lift heavier.", "Rowing toward the chest instead of the hip."],
            safetyNotes: ["Use the split stance instead of kneeling on the bench to keep pressure off the knee."],
            kneeAlternativeID: "chest_supported_row"
        ),
        Exercise(
            id: "chest_supported_row",
            name: "Chest-Supported Incline Row",
            primaryMuscle: .back,
            secondaryMuscles: [.biceps, .shoulders],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            baseWeight: WeightRange(12.5, 15),
            met: 5.0,
            symbol: "figure.strengthtraining.functional",
            instructions: [
                "Set the bench to 30–45° and lie face-down with your chest on the pad.",
                "Let the dumbbells hang straight down, palms facing each other.",
                "Row both dumbbells up until your elbows pass your torso, squeeze, then lower."
            ],
            tips: ["Keep your chest glued to the pad for strict reps."],
            commonMistakes: ["Lifting the chest off the bench.", "Shrugging instead of rowing."],
            safetyNotes: ["Fully supported — no lower-back or knee load."]
        ),
        Exercise(
            id: "db_pullover",
            name: "Dumbbell Pullover",
            primaryMuscle: .back,
            secondaryMuscles: [.chest, .triceps],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .intermediate,
            baseWeight: WeightRange(12.5, 15, perHand: false),
            met: 4.0,
            symbol: "figure.strengthtraining.traditional",
            instructions: [
                "Lie along the flat bench holding one dumbbell above your chest with both hands.",
                "With a slight elbow bend, lower the dumbbell in an arc behind your head until you feel a lat stretch.",
                "Pull it back over your chest by driving the elbows toward your hips."
            ],
            tips: ["Exhale as you pull the weight back over the chest."],
            commonMistakes: ["Bending the elbows too much.", "Arching the lower back at the bottom."],
            safetyNotes: ["Lie fully on the bench — knee-friendly alternative to pull-ups."]
        ),
        Exercise(
            id: "rear_delt_fly",
            name: "Chest-Supported Rear Delt Fly",
            primaryMuscle: .shoulders,
            secondaryMuscles: [.back],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            baseWeight: WeightRange(5, 7),
            weightIncrementKg: 1,
            met: 3.5,
            symbol: "figure.arms.open",
            instructions: [
                "Lie face-down on a 30° incline bench with light dumbbells hanging below.",
                "With soft elbows, raise the dumbbells out to the sides until level with your body.",
                "Pause and lower slowly."
            ],
            tips: ["Lead with your pinkies to feel the rear delts."],
            commonMistakes: ["Squeezing the shoulder blades instead of moving the arms.", "Using too much weight."],
            safetyNotes: ["Supported version keeps load off the lower back and knees."]
        ),
        Exercise(
            id: "hammer_curl",
            name: "Standing Hammer Curl",
            primaryMuscle: .biceps,
            secondaryMuscles: [.forearms],
            equipment: [.dumbbells],
            difficulty: .beginner,
            kneeStress: .low,
            baseWeight: WeightRange(10, 12.5),
            weightIncrementKg: 1,
            met: 3.5,
            symbol: "dumbbell.fill",
            instructions: [
                "Stand tall with dumbbells at your sides, palms facing in.",
                "Curl both dumbbells up while keeping elbows pinned to your sides.",
                "Lower slowly to full extension."
            ],
            tips: ["Squeeze the handle hard to recruit the forearms."],
            commonMistakes: ["Swinging the torso.", "Letting elbows drift forward."],
            safetyNotes: ["If standing is uncomfortable for the knee, sit on the bench."],
            kneeAlternativeID: "seated_hammer_curl"
        ),
        Exercise(
            id: "seated_hammer_curl",
            name: "Seated Hammer Curl",
            primaryMuscle: .biceps,
            secondaryMuscles: [.forearms],
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            baseWeight: WeightRange(10, 12.5),
            weightIncrementKg: 1,
            met: 3.0,
            symbol: "dumbbell.fill",
            instructions: [
                "Sit upright on the bench with dumbbells at your sides, palms facing in.",
                "Curl the dumbbells without letting your shoulders roll forward.",
                "Lower under control."
            ],
            tips: ["Back supported = stricter reps."],
            commonMistakes: ["Shortening the bottom of the range."],
            safetyNotes: ["Knee-friendly seated option."]
        ),
        Exercise(
            id: "alternating_db_curl",
            name: "Seated Alternating Dumbbell Curl",
            primaryMuscle: .biceps,
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .beginner,
            baseWeight: WeightRange(10, 12),
            weightIncrementKg: 1,
            met: 3.0,
            symbol: "dumbbell.fill",
            instructions: [
                "Sit tall with palms facing forward.",
                "Curl one dumbbell up, rotating the pinky slightly up at the top.",
                "Lower slowly and alternate arms. One rep = both arms."
            ],
            tips: ["Pause and squeeze at the top of each rep."],
            commonMistakes: ["Rocking the torso.", "Rushing the lowering phase."],
            safetyNotes: ["Seated — no knee load."]
        ),
        Exercise(
            id: "incline_db_curl",
            name: "Incline Dumbbell Curl",
            primaryMuscle: .biceps,
            equipment: [.adjustableBench, .dumbbells],
            difficulty: .intermediate,
            baseWeight: WeightRange(8, 10),
            weightIncrementKg: 1,
            met: 3.0,
            symbol: "dumbbell.fill",
            instructions: [
                "Set the bench to 45–60° and lie back with arms hanging straight down.",
                "Curl both dumbbells while keeping your upper arms still.",
                "Lower all the way to feel the stretch."
            ],
            tips: ["The stretched position builds the long head of the biceps."],
            commonMistakes: ["Bringing the elbows forward.", "Going too heavy."],
            safetyNotes: ["Seated and supported — knee-friendly."]
        )
    ]
}
