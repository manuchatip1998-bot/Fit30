//
//  Fit30TimelineProvider.swift
//  Fit30Widgets
//
//  One provider for every Fit30 widget. Reads the snapshot the iOS app
//  publishes to the App Group, emits an entry every 30 minutes until
//  midnight and a rolled-over (empty) entry at midnight.
//

import WidgetKit
import SwiftUI

struct Fit30Entry: TimelineEntry {
    let date: Date
    let snapshot: Fit30Snapshot

    static let placeholder = Fit30Entry(date: .now, snapshot: .placeholder)
}

struct Fit30TimelineProvider: TimelineProvider {
    private static let refreshInterval: TimeInterval = 30 * 60

    func placeholder(in context: Context) -> Fit30Entry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (Fit30Entry) -> Void) {
        let snapshot = context.isPreview ? Fit30Snapshot.placeholder : SharedStore.currentSnapshot()
        completion(Fit30Entry(date: .now, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Fit30Entry>) -> Void) {
        completion(Self.timeline(now: .now))
    }

    /// Builds the timeline (internal so previews/tests can reuse it).
    static func timeline(now: Date, calendar: Calendar = .current) -> Timeline<Fit30Entry> {
        let snapshot = SharedStore.currentSnapshot(now: now)
        let startOfToday = calendar.startOfDay(for: now)
        let midnight = calendar.date(byAdding: .day, value: 1, to: startOfToday)
            ?? now.addingTimeInterval(24 * 3600)

        var entries: [Fit30Entry] = []
        var date = now
        while date < midnight {
            entries.append(Fit30Entry(date: date, snapshot: snapshot))
            date = date.addingTimeInterval(refreshInterval)
        }
        // A fresh day starts empty until the app publishes a new snapshot.
        entries.append(Fit30Entry(date: midnight, snapshot: snapshot.rolledOver(to: midnight)))

        return Timeline(entries: entries, policy: .after(midnight.addingTimeInterval(refreshInterval)))
    }
}
