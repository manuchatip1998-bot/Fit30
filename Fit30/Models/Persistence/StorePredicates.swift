//
//  StorePredicates.swift
//  Fit30
//
//  Every `#Predicate` used by the repositories lives here so queries are
//  defined in one place.
//

import Foundation
import SwiftData

enum StorePredicates {
    static func workoutLog(day dayNumber: Int) -> Predicate<WorkoutLog> {
        #Predicate<WorkoutLog> { $0.dayNumber == dayNumber }
    }

    static func workoutLogs(from start: Date, to end: Date) -> Predicate<WorkoutLog> {
        #Predicate<WorkoutLog> { $0.date >= start && $0.date < end }
    }

    static func mealLogs(on day: Date) -> Predicate<MealLog> {
        #Predicate<MealLog> { $0.date == day }
    }

    static func mealLogs(from start: Date, to end: Date) -> Predicate<MealLog> {
        #Predicate<MealLog> { $0.date >= start && $0.date < end }
    }

    static func favorite(mealID: String) -> Predicate<FavoriteMeal> {
        #Predicate<FavoriteMeal> { $0.mealID == mealID }
    }

    static func waterEntries(from start: Date, to end: Date) -> Predicate<WaterEntry> {
        #Predicate<WaterEntry> { $0.date >= start && $0.date < end }
    }

    static func sleepEntries(from start: Date, to end: Date) -> Predicate<SleepEntry> {
        #Predicate<SleepEntry> { $0.day >= start && $0.day < end }
    }

    static func sleepEntry(day: Date) -> Predicate<SleepEntry> {
        #Predicate<SleepEntry> { $0.day == day }
    }

    static func measurements(from start: Date, to end: Date) -> Predicate<BodyMeasurement> {
        #Predicate<BodyMeasurement> { $0.date >= start && $0.date < end }
    }

    static func achievement(id: String) -> Predicate<UnlockedAchievement> {
        #Predicate<UnlockedAchievement> { $0.achievementID == id }
    }
}
