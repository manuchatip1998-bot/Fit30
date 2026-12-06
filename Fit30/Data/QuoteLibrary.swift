//
//  QuoteLibrary.swift
//  Fit30
//

import Foundation

struct MotivationQuote: Hashable, Sendable {
    let text: String
    let author: String
}

enum QuoteLibrary {
    static let all: [MotivationQuote] = [
        MotivationQuote(text: "You don't have to be extreme, just consistent.", author: "Fit30"),
        MotivationQuote(text: "The best project you'll ever work on is you.", author: "Fit30"),
        MotivationQuote(text: "Small daily improvements are the key to staggering long-term results.", author: "Fit30"),
        MotivationQuote(text: "Discipline is choosing between what you want now and what you want most.", author: "Fit30"),
        MotivationQuote(text: "Strong is built one rep, one meal and one night of sleep at a time.", author: "Fit30"),
        MotivationQuote(text: "Progress, not perfection.", author: "Fit30"),
        MotivationQuote(text: "Your future self is watching. Make them proud.", author: "Fit30"),
        MotivationQuote(text: "Motivation gets you started. Habit keeps you going.", author: "Fit30"),
        MotivationQuote(text: "The scale measures weight, not progress. Check the mirror, the tape and your strength.", author: "Fit30"),
        MotivationQuote(text: "Every workout you finish is a promise you kept to yourself.", author: "Fit30"),
        MotivationQuote(text: "It's not about having time. It's about making time.", author: "Fit30"),
        MotivationQuote(text: "Train smart today so you can train tomorrow.", author: "Fit30"),
        MotivationQuote(text: "Hydrate, lift, eat protein, sleep. Repeat.", author: "Fit30"),
        MotivationQuote(text: "Thirty days from now you'll be glad you started today.", author: "Fit30"),
        MotivationQuote(text: "Pain-free progress beats painful setbacks — listen to your knee.", author: "Fit30"),
        MotivationQuote(text: "One more rep. One more glass of water. One more good choice.", author: "Fit30"),
        MotivationQuote(text: "Don't count the days. Make the days count.", author: "Fit30"),
        MotivationQuote(text: "A missed workout is a pause, not the end. Show up tomorrow.", author: "Fit30"),
        MotivationQuote(text: "You are stronger than your excuses.", author: "Fit30"),
        MotivationQuote(text: "Muscle is earned in the gym and revealed in the kitchen.", author: "Fit30"),
        MotivationQuote(text: "The hardest part is showing up. You already did that.", author: "Fit30"),
        MotivationQuote(text: "Fall in love with the process and the results will follow.", author: "Fit30"),
        MotivationQuote(text: "Today's effort is tomorrow's strength.", author: "Fit30"),
        MotivationQuote(text: "Slow progress is still progress.", author: "Fit30"),
        MotivationQuote(text: "Be the person who finishes what they start.", author: "Fit30"),
        MotivationQuote(text: "Sleep is the most underrated supplement.", author: "Fit30"),
        MotivationQuote(text: "Consistency compounds.", author: "Fit30"),
        MotivationQuote(text: "Results happen over time, not overnight. Keep going.", author: "Fit30"),
        MotivationQuote(text: "Win the morning, win the day.", author: "Fit30"),
        MotivationQuote(text: "Day 30 is built on Day 1. Let's go.", author: "Fit30")
    ]

    /// A stable quote for the given date.
    static func quote(for date: Date = .now, calendar: Calendar = .current) -> MotivationQuote {
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        return all[(dayOfYear - 1) % all.count]
    }
}
