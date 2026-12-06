//
//  WorkoutTemplates.swift
//  Fit30
//
//  The weekly split:
//  Mon Push · Tue Pull · Wed Legs (knee friendly) · Thu Cardio ·
//  Fri Upper · Sat Full Body · Sun Recovery — repeated with progressive overload.
//

import Foundation

enum WorkoutTemplates {
    static func exercises(for focus: WorkoutFocus) -> [ExerciseTemplate] {
        switch focus {
        case .push:
            [
                .strength("db_bench_press", sets: 4, reps: 10, rest: 90),
                .strength("incline_db_press", sets: 4, reps: 10, rest: 90),
                .strength("seated_db_shoulder_press", sets: 4, reps: 10, rest: 90),
                .strength("db_lateral_raise", sets: 3, reps: 12, rest: 60, repStep: 3),
                .strength("db_overhead_triceps", sets: 3, reps: 12, rest: 60, repStep: 3),
                .bodyweight("bench_dip", sets: 3, reps: 10, rest: 60, step: 1)
            ]
        case .pull:
            [
                .bodyweight("negative_pullup", sets: 4, reps: 5, rest: 120, step: 1),
                .strength("one_arm_db_row", sets: 4, reps: 10, rest: 75),
                .strength("chest_supported_row", sets: 4, reps: 10, rest: 90),
                .strength("db_pullover", sets: 3, reps: 12, rest: 60, repStep: 3),
                .strength("rear_delt_fly", sets: 3, reps: 12, rest: 60, repStep: 3),
                .strength("hammer_curl", sets: 3, reps: 12, rest: 60, repStep: 3)
            ]
        case .legs:
            [
                .strength("db_rdl", sets: 4, reps: 10, rest: 90),
                .strength("goblet_box_squat", sets: 4, reps: 10, rest: 90),
                .strength("bench_hip_thrust", sets: 4, reps: 12, rest: 90, repStep: 3),
                .strength("single_leg_rdl", sets: 3, reps: 10, rest: 60),
                .bodyweight("side_lying_abduction", sets: 3, reps: 15, rest: 45, step: 2),
                .bodyweight("straight_leg_raise", sets: 3, reps: 12, rest: 45, step: 2),
                .strength("standing_calf_raise", sets: 4, reps: 15, rest: 60, repStep: 3)
            ]
        case .cardio:
            [
                .cardio("brisk_walk", minutes: 30, step: 5),
                .intervals("shadow_boxing", rounds: 4, seconds: 90, rest: 45),
                .timed("farmers_carry", sets: 4, seconds: 40, rest: 75, step: 5),
                .bodyweight("dead_bug", sets: 3, reps: 10, rest: 45, step: 1),
                .timed("forearm_plank", sets: 3, seconds: 30, rest: 45, step: 10)
            ]
        case .upper:
            [
                .strength("neutral_grip_press", sets: 4, reps: 10, rest: 90),
                .strength("one_arm_db_row", sets: 4, reps: 10, rest: 75),
                .strength("seated_arnold_press", sets: 3, reps: 10, rest: 75),
                .bodyweight("negative_chinup", sets: 3, reps: 5, rest: 120, step: 1),
                .strength("db_fly", sets: 3, reps: 12, rest: 60, repStep: 3),
                .strength("db_skull_crusher", sets: 3, reps: 12, rest: 60, repStep: 3),
                .strength("alternating_db_curl", sets: 3, reps: 12, rest: 60, repStep: 3)
            ]
        case .fullBody:
            [
                .strength("goblet_box_squat", sets: 3, reps: 10, rest: 90),
                .bodyweight("push_up", sets: 3, reps: 10, rest: 75, step: 1),
                .strength("db_rdl", sets: 3, reps: 10, rest: 90),
                .strength("chest_supported_row", sets: 3, reps: 10, rest: 75),
                .strength("seated_db_shoulder_press", sets: 3, reps: 10, rest: 75),
                .timed("farmers_carry", sets: 3, seconds: 40, rest: 75, step: 5),
                .bodyweight("dead_bug", sets: 3, reps: 10, rest: 45, step: 1)
            ]
        case .recovery:
            [
                .cardio("easy_walk", minutes: 25, step: 0),
                .mobilityReps("cat_cow_seated", sets: 2, reps: 10),
                .mobilityReps("open_book", sets: 2, reps: 8),
                .mobility("figure4_stretch", sets: 2, seconds: 45),
                .mobility("towel_hamstring_stretch", sets: 2, seconds: 45),
                .mobility("standing_hip_flexor_stretch", sets: 2, seconds: 40),
                .mobilityReps("heel_slides", sets: 2, reps: 12),
                .mobility("box_breathing", sets: 1, seconds: 300, rest: 0)
            ]
        }
    }

    static func warmUp(for focus: WorkoutFocus) -> [String] {
        switch focus {
        case .push, .upper:
            [
                "3–5 min brisk walk or marching in place",
                "Arm circles — 10 forward, 10 backward",
                "Towel shoulder pass-throughs × 10",
                "2 light warm-up sets of the first exercise"
            ]
        case .pull:
            [
                "3–5 min brisk walk",
                "Arm swings across the chest × 15",
                "Scapular squeezes × 12",
                "1 light set of chest-supported rows"
            ]
        case .legs:
            [
                "5 min easy walk",
                "Glute bridges × 12",
                "Side-lying leg raises × 10 each side",
                "Bodyweight hip hinges × 10",
                "Heel slides × 10 each leg (pain-free range)"
            ]
        case .fullBody:
            [
                "5 min brisk walk",
                "Bodyweight hip hinges × 10",
                "Glute bridges × 10",
                "Arm circles × 10 each direction"
            ]
        case .cardio:
            [
                "3 min easy walk",
                "Ankle circles × 10 each side",
                "Arm swings × 15"
            ]
        case .recovery:
            [
                "1 min slow nasal breathing",
                "Gentle neck and shoulder rolls"
            ]
        }
    }

    static func coolDown(for focus: WorkoutFocus) -> [String] {
        switch focus {
        case .recovery:
            ["Sip water and note how your knee feels today"]
        case .legs:
            [
                "3 min easy walk",
                "Lying hamstring stretch — 30 s each leg",
                "Figure-4 glute stretch — 30 s each side",
                "Standing calf stretch against the wall — 30 s each"
            ]
        default:
            [
                "3 min easy walk",
                "Doorway chest stretch — 30 s",
                "Cross-body shoulder stretch — 30 s each side",
                "Box breathing — 1 min"
            ]
        }
    }
}
