//
//  Fit30Schema.swift
//  Fit30
//
//  Versioned schema + migration plan so future model changes can migrate
//  existing on-device data safely.
//

import Foundation
import SwiftData

enum Fit30SchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }

    static var models: [any PersistentModel.Type] {
        [
            UserProfile.self,
            WorkoutLog.self,
            ExerciseLog.self,
            MealLog.self,
            FavoriteMeal.self,
            WaterEntry.self,
            SleepEntry.self,
            BodyMeasurement.self,
            ProgressPhoto.self,
            UnlockedAchievement.self
        ]
    }
}

enum Fit30MigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [Fit30SchemaV1.self] }

    /// Add `MigrationStage.lightweight(fromVersion:toVersion:)` entries here when
    /// introducing `Fit30SchemaV2`.
    static var stages: [MigrationStage] { [] }
}

enum PersistenceController {
    /// Builds the on-device (offline) store. Everything lives locally; no CloudKit.
    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: Fit30SchemaV1.self)
        let configuration = ModelConfiguration(
            "Fit30",
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            allowsSave: true,
            cloudKitDatabase: .none
        )
        return try ModelContainer(
            for: schema,
            migrationPlan: Fit30MigrationPlan.self,
            configurations: [configuration]
        )
    }

    /// Falls back to an in-memory store if the persistent store cannot be opened,
    /// so the app still launches (data from this session will not persist).
    static func makeContainerOrFallback() -> (container: ModelContainer, isFallback: Bool) {
        do {
            return (try makeContainer(), false)
        } catch {
            Log.persistence.error("Persistent store failed: \(error.localizedDescription, privacy: .public). Using in-memory store.")
            do {
                return (try makeContainer(inMemory: true), true)
            } catch {
                fatalError("Unable to create even an in-memory ModelContainer: \(error)")
            }
        }
    }
}
