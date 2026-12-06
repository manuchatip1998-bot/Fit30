//
//  WorkoutSupport.swift
//  Fit30
//
//  Helpers shared by the Workout feature screens.
//

import SwiftUI

/// Maps a program day's prescriptions onto what the user actually logged
/// (e.g. an exercise swapped to its knee-friendly alternative mid-session).
@MainActor
enum WorkoutPrescriptionResolver {
    static func effectivePrescriptions(for day: WorkoutDay, log: WorkoutLog?, container: AppContainer) -> [ExercisePrescription] {
        guard let log else { return day.exercises }
        let startDate = container.profile.programStartDate
        let options = container.programOptions
        return day.exercises.map { prescription in
            guard let exerciseLog = log.exercises.first(where: { $0.order == prescription.order }),
                  exerciseLog.exerciseID != prescription.exercise.id,
                  let logged = ExerciseLibrary.exercise(id: exerciseLog.exerciseID) else {
                return prescription
            }
            return container.programService.swap(prescription, with: logged, startDate: startDate, options: options)
        }
    }

    /// Calories for a (partially) completed session: each exercise's estimate
    /// scaled by the share of its sets that were done, plus the warm-up.
    static func estimatedCalories(prescriptions: [ExercisePrescription], log: WorkoutLog) -> Int {
        var total = 0.0
        var doneRatioSum = 0.0
        for prescription in prescriptions {
            guard let exerciseLog = log.exercises.first(where: { $0.order == prescription.order }) else { continue }
            let ratio: Double
            if exerciseLog.isCompleted {
                ratio = 1
            } else if exerciseLog.sets.isEmpty {
                ratio = 0
            } else {
                ratio = Double(exerciseLog.completedSets) / Double(exerciseLog.sets.count)
            }
            total += Double(prescription.estimatedCalories) * ratio
            doneRatioSum += ratio
        }
        let overall = prescriptions.isEmpty ? 0 : doneRatioSum / Double(prescriptions.count)
        return Int((total + 35 * overall).rounded())
    }
}

extension ExerciseFeel {
    var tint: Color {
        switch self {
        case .easy: Fit30Palette.success
        case .justRight: Fit30Palette.water
        case .hard: Fit30Palette.warning
        case .pain: Fit30Palette.danger
        }
    }

    var guidance: String {
        switch self {
        case .easy: "I could do 3+ more reps. Fit30 will suggest a heavier dumbbell."
        case .justRight: "Challenging but every rep was clean."
        case .hard: "I barely finished or missed reps."
        case .pain: "Something hurt (e.g. the knee). Fit30 will offer a safer alternative."
        }
    }
}

extension KneeStress {
    var tint: Color {
        switch self {
        case .none: Fit30Palette.success
        case .low: Fit30Palette.steps
        case .moderate: Fit30Palette.warning
        case .high: Fit30Palette.danger
        }
    }
}

/// Wrapping row of chips that reflows at large Dynamic Type sizes.
struct WorkoutChipFlow: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widest: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: min(widest, maxWidth), height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

/// Card with a title and a numbered or bulleted list.
struct WorkoutListCard: View {
    let title: String
    let symbol: String
    let items: [String]
    var tint: Color = Theme.accent
    var numbered = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Label(title, systemImage: symbol)
                .font(.headline)
                .foregroundStyle(tint)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    if numbered {
                        Text("\(index + 1)")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundStyle(.white)
                            .frame(minWidth: 22, minHeight: 22)
                            .background(tint.opacity(0.85), in: Circle())
                    } else {
                        Circle()
                            .fill(tint)
                            .frame(width: 6, height: 6)
                            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 2 }
                    }
                    Text(item)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }
}
