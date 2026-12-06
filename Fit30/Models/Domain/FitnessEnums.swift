//
//  FitnessEnums.swift
//  Fit30
//
//  Value types describing the training domain.
//

import Foundation

enum MuscleGroup: String, Codable, CaseIterable, Identifiable, Sendable {
    case chest, back, shoulders, biceps, triceps, forearms
    case quadriceps, hamstrings, glutes, calves, core
    case fullBody, cardio, mobility

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chest: "Chest"
        case .back: "Back"
        case .shoulders: "Shoulders"
        case .biceps: "Biceps"
        case .triceps: "Triceps"
        case .forearms: "Forearms"
        case .quadriceps: "Quadriceps"
        case .hamstrings: "Hamstrings"
        case .glutes: "Glutes"
        case .calves: "Calves"
        case .core: "Core"
        case .fullBody: "Full Body"
        case .cardio: "Cardio"
        case .mobility: "Mobility"
        }
    }

    var symbol: String {
        switch self {
        case .chest, .triceps, .shoulders: "figure.strengthtraining.traditional"
        case .back, .biceps, .forearms: "figure.strengthtraining.functional"
        case .quadriceps, .hamstrings, .glutes, .calves: "figure.cross.training"
        case .core: "figure.core.training"
        case .fullBody: "figure.mixed.cardio"
        case .cardio: "figure.walk"
        case .mobility: "figure.flexibility"
        }
    }
}

enum Equipment: String, Codable, CaseIterable, Identifiable, Sendable {
    case adjustableBench, dumbbells, pullUpBar, yogaMat, bodyweight

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .adjustableBench: "Adjustable Bench"
        case .dumbbells: "Dumbbells"
        case .pullUpBar: "Pull-up Bar"
        case .yogaMat: "Yoga Mat"
        case .bodyweight: "Bodyweight"
        }
    }

    var symbol: String {
        switch self {
        case .adjustableBench: "chair.lounge.fill"
        case .dumbbells: "dumbbell.fill"
        case .pullUpBar: "figure.climbing"
        case .yogaMat: "figure.yoga"
        case .bodyweight: "figure.stand"
        }
    }

    /// Equipment the user can toggle in their profile (bodyweight is always available).
    static var selectable: [Equipment] { [.adjustableBench, .dumbbells, .pullUpBar, .yogaMat] }
}

enum Difficulty: String, Codable, CaseIterable, Comparable, Sendable {
    case beginner, intermediate, advanced

    var displayName: String { rawValue.capitalized }

    var level: Int {
        switch self {
        case .beginner: 1
        case .intermediate: 2
        case .advanced: 3
        }
    }

    static func < (lhs: Difficulty, rhs: Difficulty) -> Bool { lhs.level < rhs.level }
}

/// How the work of an exercise is measured.
enum ExerciseKind: String, Codable, Sendable {
    /// Sets × repetitions (optionally with dumbbells).
    case strength
    /// Sets × seconds (planks, carries, holds).
    case timed
    /// Continuous minutes (walking, boxing).
    case cardio
    /// Stretch or breathing work held for seconds.
    case mobility
}

/// Relative load on the knee joint. Fit30 never programs `.high`.
enum KneeStress: Int, Codable, Comparable, Sendable {
    case none = 0, low, moderate, high

    var displayName: String {
        switch self {
        case .none: "No knee load"
        case .low: "Low knee load"
        case .moderate: "Moderate knee load"
        case .high: "High knee load"
        }
    }

    static func < (lhs: KneeStress, rhs: KneeStress) -> Bool { lhs.rawValue < rhs.rawValue }
}

/// The weekly split. Mapped from the calendar weekday so Monday is always Push.
enum WorkoutFocus: String, Codable, CaseIterable, Identifiable, Sendable {
    case push, pull, legs, cardio, upper, fullBody, recovery

    var id: String { rawValue }

    var title: String {
        switch self {
        case .push: "Push"
        case .pull: "Pull"
        case .legs: "Legs (Knee Friendly)"
        case .cardio: "Low-Impact Cardio"
        case .upper: "Upper Body"
        case .fullBody: "Full Body"
        case .recovery: "Active Recovery"
        }
    }

    var shortTitle: String {
        switch self {
        case .push: "Push"
        case .pull: "Pull"
        case .legs: "Legs"
        case .cardio: "Cardio"
        case .upper: "Upper"
        case .fullBody: "Full Body"
        case .recovery: "Recovery"
        }
    }

    var subtitle: String {
        switch self {
        case .push: "Chest · Shoulders · Triceps"
        case .pull: "Back · Rear Delts · Biceps"
        case .legs: "Glutes · Hamstrings · Calves"
        case .cardio: "Walking · Boxing · Core"
        case .upper: "Chest · Back · Arms"
        case .fullBody: "Total-body strength"
        case .recovery: "Mobility · Walking · Breathing"
        }
    }

    var symbol: String {
        switch self {
        case .push: "figure.strengthtraining.traditional"
        case .pull: "figure.strengthtraining.functional"
        case .legs: "figure.cross.training"
        case .cardio: "figure.walk.motion"
        case .upper: "dumbbell.fill"
        case .fullBody: "figure.mixed.cardio"
        case .recovery: "figure.cooldown"
        }
    }

    /// `Calendar.component(.weekday)` uses 1 = Sunday … 7 = Saturday.
    static func forWeekday(_ weekday: Int) -> WorkoutFocus {
        switch weekday {
        case 2: .push
        case 3: .pull
        case 4: .legs
        case 5: .cardio
        case 6: .upper
        case 7: .fullBody
        default: .recovery
        }
    }

    var weekdayName: String {
        switch self {
        case .push: "Monday"
        case .pull: "Tuesday"
        case .legs: "Wednesday"
        case .cardio: "Thursday"
        case .upper: "Friday"
        case .fullBody: "Saturday"
        case .recovery: "Sunday"
        }
    }

    var isStrengthDay: Bool {
        switch self {
        case .push, .pull, .legs, .upper, .fullBody: true
        case .cardio, .recovery: false
        }
    }
}

/// How the user felt an exercise went. Drives the "increase dumbbell" logic.
enum ExerciseFeel: String, Codable, CaseIterable, Identifiable, Sendable {
    case easy, justRight, hard, pain

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .easy: "Easy"
        case .justRight: "Just Right"
        case .hard: "Hard"
        case .pain: "Pain"
        }
    }

    var symbol: String {
        switch self {
        case .easy: "face.smiling"
        case .justRight: "hand.thumbsup.fill"
        case .hard: "flame.fill"
        case .pain: "bandage.fill"
        }
    }
}

enum Gender: String, Codable, CaseIterable, Identifiable, Sendable {
    case male, female, other

    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}

enum MedicalCondition: String, Codable, CaseIterable, Identifiable, Sendable {
    case g6pdDeficiency
    case kneeInjury
    case lowerBackPain
    case shoulderInjury

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .g6pdDeficiency: "G6PD Deficiency"
        case .kneeInjury: "Knee Injury"
        case .lowerBackPain: "Lower Back Pain"
        case .shoulderInjury: "Shoulder Injury"
        }
    }

    var symbol: String {
        switch self {
        case .g6pdDeficiency: "drop.triangle.fill"
        case .kneeInjury: "figure.walk.motion.trianglebadge.exclamationmark"
        case .lowerBackPain: "figure.stand"
        case .shoulderInjury: "figure.arms.open"
        }
    }

    var guidance: String {
        switch self {
        case .g6pdDeficiency:
            "No fava beans. Supplements show a safety warning first. Tell every doctor and pharmacist you have G6PD deficiency."
        case .kneeInjury:
            "No jumping, no burpees, no deep squats. Every leg exercise has a knee-friendly alternative."
        case .lowerBackPain:
            "Keep a neutral spine, use bench support for rows and reduce RDL range if you feel back pain."
        case .shoulderInjury:
            "Use a neutral grip and stop overhead work if you feel pinching."
        }
    }
}

enum PhotoPose: String, Codable, CaseIterable, Identifiable, Sendable {
    case front, side, back

    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}
