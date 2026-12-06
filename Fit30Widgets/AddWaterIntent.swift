//
//  AddWaterIntent.swift
//  Fit30Widgets
//
//  Interactive widget button: logs water without opening the app.
//  The entry is queued in the App Group and imported into SwiftData by the
//  iOS app the next time it becomes active (`AppContainer.ingestPendingWidgetWater`).
//

import AppIntents
import WidgetKit

struct AddWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Water"
    static var description = IntentDescription("Adds water to today's Fit30 hydration total.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Amount (ml)", default: 250)
    var amountMl: Int

    init() {}

    init(amountMl: Int) {
        self.amountMl = amountMl
    }

    func perform() async throws -> some IntentResult {
        let amount = min(max(amountMl, 50), 2_000)
        SharedStore.enqueueWater(amount, source: "widget")
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
