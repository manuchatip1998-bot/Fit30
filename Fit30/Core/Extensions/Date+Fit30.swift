//
//  Date+Fit30.swift
//  Fit30
//

import Foundation

extension Date {
    var startOfDay: Date { Calendar.current.startOfDay(for: self) }

    var endOfDay: Date { Calendar.current.date(byAdding: .day, value: 1, to: startOfDay) ?? self }

    func adding(days: Int, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: days, to: self) ?? self
    }

    /// Whole days from `self` to `other` (start-of-day based).
    func days(until other: Date, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: self), to: calendar.startOfDay(for: other)).day ?? 0
    }

    /// Monday of the week containing `self`.
    func startOfWeekMonday(calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: self)
        let weekday = calendar.component(.weekday, from: start) // 1 = Sunday
        let offset = (weekday + 5) % 7 // Monday → 0, Sunday → 6
        return start.adding(days: -offset, calendar: calendar)
    }

    var startOfMonth: Date {
        let calendar = Calendar.current
        return calendar.date(from: calendar.dateComponents([.year, .month], from: self)) ?? startOfDay
    }

    /// Minutes after midnight.
    var minutesFromMidnight: Int {
        let components = Calendar.current.dateComponents([.hour, .minute], from: self)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }

    /// Today (or `reference`'s day) at the given minutes after midnight.
    static func at(minutes: Int, on reference: Date = .now) -> Date {
        reference.startOfDay.addingTimeInterval(TimeInterval(minutes * 60))
    }
}

extension DateInterval {
    /// The `count` days ending with `date` (inclusive).
    static func lastDays(_ count: Int, endingOn date: Date = .now) -> DateInterval {
        let end = date.endOfDay
        let start = end.adding(days: -count)
        return DateInterval(start: start, end: end)
    }
}

extension Int {
    /// "7:30 AM" style string for minutes after midnight.
    var timeOfDayText: String {
        Date.at(minutes: self).formatted(date: .omitted, time: .shortened)
    }
}

extension Double {
    /// Fixed decimals with trailing ".0" removed.
    func formatted(decimals: Int) -> String {
        let text = String(format: "%.\(decimals)f", self)
        guard decimals > 0, text.hasSuffix(String(repeating: "0", count: decimals)) else { return text }
        return String(text.dropLast(decimals + 1))
    }

    var litersText: String { (self / 1000).formatted(decimals: 2) + " L" }
}

extension TimeInterval {
    /// "1:05:12" or "05:12".
    var clockText: String {
        let total = Int(self.rounded())
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%02d:%02d", minutes, seconds)
    }

    /// "7 h 45 m".
    var hoursMinutesText: String {
        let total = Int(self / 60)
        return "\(total / 60) h \(total % 60) m"
    }
}
