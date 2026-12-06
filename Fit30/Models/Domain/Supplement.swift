//
//  Supplement.swift
//  Fit30
//

import Foundation

/// Risk classification for people with G6PD deficiency.
enum G6PDRisk: String, Codable, Comparable, Sendable {
    case safe, caution, avoid

    var displayName: String {
        switch self {
        case .safe: "Generally considered safe"
        case .caution: "Use with caution"
        case .avoid: "Avoid"
        }
    }

    var symbol: String {
        switch self {
        case .safe: "checkmark.shield.fill"
        case .caution: "exclamationmark.triangle.fill"
        case .avoid: "xmark.octagon.fill"
        }
    }

    private var rank: Int {
        switch self {
        case .safe: 0
        case .caution: 1
        case .avoid: 2
        }
    }

    static func < (lhs: G6PDRisk, rhs: G6PDRisk) -> Bool { lhs.rank < rhs.rank }
}

struct Supplement: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let purpose: String
    let typicalDose: String
    let g6pdRisk: G6PDRisk
    let notes: String
    let symbol: String
}
