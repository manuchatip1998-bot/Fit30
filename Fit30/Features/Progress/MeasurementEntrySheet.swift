//
//  MeasurementEntrySheet.swift
//  Fit30
//
//  Log weight, body fat and circumferences (waist, chest, arm, thigh, hip, neck).
//

import Observation
import SwiftUI

@MainActor
@Observable
final class MeasurementEntryViewModel {
    @ObservationIgnored let container: AppContainer

    var date = Date.now
    var weight: Double?
    var bodyFat: Double?
    var waist: Double?
    var chest: Double?
    var arm: Double?
    var thigh: Double?
    var hip: Double?
    var neck: Double?
    var note = ""

    private(set) var gender: Gender = .male
    private(set) var heightCm: Double = 183
    @ObservationIgnored private var didLoad = false

    init(container: AppContainer) {
        self.container = container
    }

    /// Prefills every field with the latest logged value.
    func load() {
        guard !didLoad else { return }
        didLoad = true
        let profile = container.profile
        let repository = container.measurementRepository
        gender = profile.gender
        heightCm = profile.heightCm
        weight = profile.currentWeightKg
        bodyFat = repository.latestValue(for: .bodyFat)
        waist = repository.latestValue(for: .waist) ?? profile.startWaistCm
        chest = repository.latestValue(for: .chest)
        arm = repository.latestValue(for: .arm)
        thigh = repository.latestValue(for: .thigh)
        hip = repository.latestValue(for: .hip)
        neck = repository.latestValue(for: .neck)
    }

    var estimatedBodyFat: Double? {
        guard let waist, let neck else { return nil }
        return BodyMath.navyBodyFat(gender: gender, heightCm: heightCm, waistCm: waist, neckCm: neck, hipCm: hip)
    }

    func applyEstimatedBodyFat() {
        guard let estimate = estimatedBodyFat else { return }
        bodyFat = (estimate * 10).rounded() / 10
        container.haptics.play(.selection)
    }

    var bmiPreview: Double? {
        weight.map { BodyMath.bmi(weightKg: $0, heightCm: heightCm) }
    }

    private var circumferences: [(String, Double?)] {
        [("Waist", waist), ("Chest", chest), ("Arm", arm), ("Thigh", thigh), ("Hip", hip), ("Neck", neck)]
    }

    var hasAnyValue: Bool {
        weight != nil || bodyFat != nil || circumferences.contains { $0.1 != nil }
    }

    var validationMessage: String? {
        if let weight, !(30...300).contains(weight) { return "Weight should be between 30 and 300 kg." }
        if let bodyFat, !(2...70).contains(bodyFat) { return "Body fat should be between 2 and 70 %." }
        for (name, value) in circumferences {
            if let value, !(10...250).contains(value) { return "\(name) should be between 10 and 250 cm." }
        }
        if date > .now.addingTimeInterval(60) { return "The date can't be in the future." }
        return nil
    }

    var canSave: Bool { hasAnyValue && validationMessage == nil }

    /// Saves the measurement. Returns `true` on success.
    @discardableResult
    func save() -> Bool {
        guard canSave else { return false }
        let repository = container.measurementRepository
        let latestWeightDate = repository.all().last { $0.weightKg != nil }?.date

        let measurement = BodyMeasurement(
            date: date,
            weightKg: weight.map(Self.round1),
            bodyFatPercent: bodyFat.map(Self.round1),
            waistCm: waist.map(Self.round1),
            chestCm: chest.map(Self.round1),
            armCm: arm.map(Self.round1),
            thighCm: thigh.map(Self.round1),
            hipCm: hip.map(Self.round1),
            neckCm: neck.map(Self.round1),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        repository.add(measurement)

        if let weight {
            let rounded = Self.round1(weight)
            let profile = container.profile
            // Back-dated entries must not overwrite a newer current weight.
            if latestWeightDate.map({ date >= $0 }) ?? true {
                profile.currentWeightKg = rounded
                profile.updatedAt = .now
                container.profileRepository.save()
            }
            if profile.healthKitEnabled {
                let health = container.health
                let date = date
                Task { try? await health.saveWeight(rounded, date: date) }
            }
        }

        container.haptics.play(.success)
        container.notifyDataChanged()
        container.evaluateProgress()
        return true
    }

    private static func round1(_ value: Double) -> Double { (value * 10).rounded() / 10 }
}

struct MeasurementEntrySheet: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        MeasurementEntryForm(viewModel: MeasurementEntryViewModel(container: container))
    }
}

struct MeasurementEntryForm: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: MeasurementEntryViewModel

    init(viewModel: MeasurementEntryViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Date", selection: $viewModel.date, in: ...Date.now, displayedComponents: [.date, .hourAndMinute])
                } footer: {
                    Text("Weigh in at the same time each morning, after the bathroom and before eating.")
                }

                Section("Body") {
                    NumberFieldRow(title: "Weight", value: $viewModel.weight, unit: "kg", symbol: BodyMetric.weight.symbol)
                    NumberFieldRow(title: "Body Fat", value: $viewModel.bodyFat, unit: "%", symbol: BodyMetric.bodyFat.symbol)
                    if let estimate = viewModel.estimatedBodyFat {
                        Button {
                            viewModel.applyEstimatedBodyFat()
                        } label: {
                            Label("Use US Navy estimate: \(estimate.formatted(decimals: 1)) %", systemImage: "function")
                        }
                    } else {
                        Text("Enter waist and neck to estimate body fat (US Navy method).")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    if let bmi = viewModel.bmiPreview {
                        LabeledContent("BMI", value: "\(bmi.formatted(decimals: 1)) · \(BodyMath.bmiCategory(bmi))")
                    }
                }

                Section("Circumferences") {
                    NumberFieldRow(title: "Waist", value: $viewModel.waist, unit: "cm", symbol: BodyMetric.waist.symbol)
                    NumberFieldRow(title: "Chest", value: $viewModel.chest, unit: "cm", symbol: BodyMetric.chest.symbol)
                    NumberFieldRow(title: "Arm", value: $viewModel.arm, unit: "cm", symbol: BodyMetric.arm.symbol)
                    NumberFieldRow(title: "Thigh", value: $viewModel.thigh, unit: "cm", symbol: BodyMetric.thigh.symbol)
                    NumberFieldRow(title: "Hip", value: $viewModel.hip, unit: "cm", symbol: BodyMetric.hip.symbol)
                    NumberFieldRow(title: "Neck", value: $viewModel.neck, unit: "cm", symbol: BodyMetric.neck.symbol)
                }

                Section("Note") {
                    TextField("Optional note (e.g. after a refeed day)", text: $viewModel.note, axis: .vertical)
                        .lineLimit(2...4)
                }

                if let message = viewModel.validationMessage {
                    Section {
                        Label(message, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(Fit30Palette.warning)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.screenBackground)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Log Measurement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.save() { dismiss() }
                    }
                    .fontWeight(.bold)
                    .disabled(!viewModel.canSave)
                }
            }
            .task { viewModel.load() }
        }
        .presentationDragIndicator(.visible)
    }
}

#Preview("Measurement Entry") {
    MeasurementEntrySheet()
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
