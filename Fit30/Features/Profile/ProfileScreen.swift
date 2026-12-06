//
//  ProfileScreen.swift
//  Fit30
//
//  Edit goal, weight, target date, equipment, medical conditions,
//  reminders and Apple Health.
//

import SwiftUI

struct ProfileScreen: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        NavigationStack {
            ProfileView(viewModel: ProfileViewModel(container: container))
        }
    }
}

struct ProfileView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: ProfileViewModel
    @State private var showRestartConfirm = false
    @State private var showOnboarding = false
    @State private var newStartDate = Date.now

    init(viewModel: ProfileViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            headerSection
            goalsSection
            targetsSection
            programSection
            equipmentSection
            medicalSection
            notificationsSection
            healthSection
            motivationSection
            aboutSection
        }
        .fit30ScreenBackground()
        .navigationTitle("Profile")
        .modifier(ProfileAutosave(profile: viewModel.profile, save: viewModel.save))
        .onChange(of: viewModel.reminders) { _, _ in viewModel.saveReminders() }
        .task { await viewModel.load() }
        .sheet(isPresented: $showRestartConfirm) { restartSheet }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView { showOnboarding = false }
        }
    }

    // MARK: Sections

    private var goalsSection: some View {
        @Bindable var profile = viewModel.profile
        @Bindable var viewModel = viewModel
        return Section {
            HStack {
                Label("Current weight", systemImage: "scalemass.fill")
                Spacer()
                TextField("kg", value: $viewModel.weightEntry, format: .number.precision(.fractionLength(0...1)))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 80)
                    .monospacedDigit()
                Text("kg").foregroundStyle(.secondary)
                Button("Log") { viewModel.logWeight() }
                    .buttonStyle(.borderless)
                    .fontWeight(.semibold)
            }
            .sensoryFeedback(.success, trigger: viewModel.showWeightSaved)

            Stepper(value: $profile.goalWeightKg, in: 50...150, step: 0.5) {
                LabeledContent("Goal weight", value: "\(profile.goalWeightKg.formatted(decimals: 1)) kg")
            }
            Stepper(value: $profile.goalWaistCm, in: 60...140, step: 1) {
                LabeledContent("Goal waist", value: "\(Int(profile.goalWaistCm)) cm")
            }
            DatePicker("Target date", selection: $profile.targetDate, in: Date.now..., displayedComponents: .date)

            VStack(alignment: .leading, spacing: 4) {
                Text("Needs \(viewModel.requiredWeeklyLossKg.formatted(decimals: 2)) kg/week over \(viewModel.weeksToTarget) weeks")
                    .font(.footnote.monospacedDigit())
                if viewModel.isTargetAggressive {
                    Label("Faster than ~1% of body weight per week — consider a later target date to protect muscle.", systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(Fit30Palette.warning)
                }
            }
        } header: {
            Text("Goals")
        }
    }

    private var targetsSection: some View {
        @Bindable var profile = viewModel.profile
        return Section {
            Stepper(value: $profile.calorieTarget, in: 1600...3200, step: 50) {
                LabeledContent("Calories", value: "\(profile.calorieTarget) kcal")
            }
            if profile.calorieAdjustment != 0 {
                HStack {
                    Label("Smart adjustment \(profile.calorieAdjustment) kcal", systemImage: "wand.and.stars")
                        .font(.footnote)
                    Spacer()
                    Button("Reset") { viewModel.resetCalorieAdjustment() }
                        .buttonStyle(.borderless)
                }
            }
            Stepper(value: $profile.proteinTarget, in: 100...250, step: 5) {
                LabeledContent("Protein", value: "\(profile.proteinTarget) g")
            }
            Stepper(value: $profile.carbsTarget, in: 80...350, step: 5) {
                LabeledContent("Carbs", value: "\(profile.carbsTarget) g")
            }
            Stepper(value: $profile.fatTarget, in: 30...120, step: 5) {
                LabeledContent("Fat", value: "\(profile.fatTarget) g")
            }
            Stepper(value: $profile.waterGoalMl, in: 2000...5000, step: 250) {
                LabeledContent("Water", value: Double(profile.waterGoalMl).litersText)
            }
            Stepper(value: $profile.sleepGoalHours, in: 6...10, step: 0.25) {
                LabeledContent("Sleep", value: "\(profile.sleepGoalHours.formatted(decimals: 2)) h")
            }
            Stepper(value: $profile.stepGoal, in: 3000...20000, step: 500) {
                LabeledContent("Steps", value: profile.stepGoal.formatted())
            }
        } header: {
            Text("Daily Targets")
        } footer: {
            Text("Estimated BMR \(viewModel.bmr) kcal · maintenance ≈ \(viewModel.maintenanceCalories) kcal. Fit30 recommends 2,200–2,400 kcal and 170–190 g protein for you.")
        }
    }

    private var programSection: some View {
        @Bindable var profile = viewModel.profile
        return Section {
            LabeledContent("Started", value: profile.programStartDate.formatted(date: .abbreviated, time: .omitted))
            LabeledContent("Day 30", value: viewModel.programEndDate.formatted(date: .abbreviated, time: .omitted))
            Toggle(isOn: $profile.kneePainMode) {
                Label("Knee Pain Mode", systemImage: "figure.walk.motion.trianglebadge.exclamationmark")
            }
            Button("Restart program…") {
                newStartDate = .now
                showRestartConfirm = true
            }
        } header: {
            Text("30-Day Program")
        } footer: {
            Text("Knee Pain Mode automatically swaps every knee-loading exercise for its knee-friendly alternative.")
        }
    }

    private var equipmentSection: some View {
        Section("Equipment") {
            ForEach(Equipment.selectable) { equipment in
                Toggle(isOn: Binding(
                    get: { viewModel.profile.equipment.contains(equipment) },
                    set: { viewModel.toggleEquipment(equipment, isOn: $0) }
                )) {
                    Label(equipment.displayName, systemImage: equipment.symbol)
                }
            }
        }
    }

    private var medicalSection: some View {
        let profile = viewModel.profile
        return Section {
            ForEach(MedicalCondition.allCases) { condition in
                Toggle(isOn: Binding(
                    get: { profile.medicalConditions.contains(condition) },
                    set: { viewModel.toggleCondition(condition, isOn: $0) }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Label(condition.displayName, systemImage: condition.symbol)
                        if profile.medicalConditions.contains(condition) {
                            Text(condition.guidance)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            if profile.hasKneeInjury {
                DisclosureGroup("Knee safety rules") {
                    ForEach(InjurySafetyService.kneeRules, id: \.self) { rule in
                        Label(rule, systemImage: "checkmark.shield")
                            .font(.footnote)
                    }
                }
            }
            if profile.hasG6PD {
                NavigationLink {
                    SupplementsScreen()
                } label: {
                    Label("Supplements & G6PD safety", systemImage: "pills.fill")
                }
            }
        } header: {
            Text("Medical Conditions")
        } footer: {
            Text("Fit30 offers general fitness information, not medical advice. Check with your doctor before changing your diet, training or supplements.")
        }
    }

    private var notificationsSection: some View {
        @Bindable var viewModel = viewModel
        return Section {
            if !viewModel.notificationsAuthorized {
                Button {
                    Task { await viewModel.requestNotifications() }
                } label: {
                    Label("Enable notifications", systemImage: "bell.badge.fill")
                }
            }
            Toggle("Workout reminder", isOn: $viewModel.reminders.workoutEnabled)
            if viewModel.reminders.workoutEnabled {
                DatePicker("Time", selection: minutesBinding(\.workoutMinutes), displayedComponents: .hourAndMinute)
            }
            Toggle("Meal reminders", isOn: $viewModel.reminders.mealsEnabled)
            Toggle("Water reminders", isOn: $viewModel.reminders.waterEnabled)
            if viewModel.reminders.waterEnabled {
                Stepper("Every \(viewModel.reminders.waterIntervalHours) h", value: $viewModel.reminders.waterIntervalHours, in: 1...4)
            }
            Toggle("Sleep reminder", isOn: $viewModel.reminders.sleepEnabled)
            if viewModel.reminders.sleepEnabled {
                DatePicker("Bedtime", selection: minutesBinding(\.bedtimeMinutes), displayedComponents: .hourAndMinute)
            }
            Toggle("Weekly review (Sun 7 PM)", isOn: $viewModel.reminders.weeklyReviewEnabled)
        } header: {
            Text("Notifications")
        }
    }

    private var healthSection: some View {
        Section {
            Toggle(isOn: Binding(
                get: { viewModel.profile.healthKitEnabled },
                set: { newValue in Task { await viewModel.setHealthKit(enabled: newValue) } }
            )) {
                Label("Sync with Apple Health", systemImage: "heart.fill")
            }
            if let message = viewModel.healthMessage {
                Text(message).font(.footnote).foregroundStyle(.secondary)
            }
        } header: {
            Text("Apple Health")
        } footer: {
            Text("Reads steps, active calories, heart rate, weight and sleep. Writes workouts, weight, water, nutrition and sleep. Everything else stays offline on this iPhone.")
        }
    }

    private var motivationSection: some View {
        Section("Motivation") {
            NavigationLink {
                AchievementsScreen()
            } label: {
                Label("Achievements & Level", systemImage: "trophy.fill")
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            LabeledContent("Apple Watch", value: "Workout timer · water · heart rate")
            LabeledContent("Widgets", value: "Home & Lock Screen")
            LabeledContent("Storage", value: container.isUsingFallbackStore ? "Temporary (error)" : "On-device (offline)")
            Button("Replay welcome tour") { showOnboarding = true }
            LabeledContent("Version", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
        }
    }

    private var headerSection: some View {
        Section {
            HStack(spacing: Theme.Spacing.m) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Theme.accent.gradient)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    TextField("Name", text: Binding(
                        get: { viewModel.profile.name },
                        set: { viewModel.profile.name = $0; viewModel.save() }
                    ))
                    .font(.title3.bold())
                    .textInputAutocapitalization(.words)
                    Text("\(viewModel.profile.age) y · \(viewModel.profile.gender.displayName) · \(Int(viewModel.profile.heightCm)) cm")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 6) {
                        TagChip(text: "BMI \(viewModel.bmi.formatted(decimals: 1))", tint: Fit30Palette.water)
                        TagChip(text: viewModel.bmiCategory, tint: Fit30Palette.warning)
                    }
                }
            }
            .padding(.vertical, 4)

            Stepper(value: Binding(get: { viewModel.profile.age }, set: { viewModel.profile.age = $0; viewModel.save() }), in: 14...90) {
                LabeledContent("Age", value: "\(viewModel.profile.age)")
            }
            Stepper(value: Binding(get: { viewModel.profile.heightCm }, set: { viewModel.profile.heightCm = $0; viewModel.save() }), in: 120...230, step: 1) {
                LabeledContent("Height", value: "\(Int(viewModel.profile.heightCm)) cm")
            }
            Picker("Gender", selection: Binding(get: { viewModel.profile.gender }, set: { viewModel.profile.gender = $0; viewModel.save() })) {
                ForEach(Gender.allCases) { Text($0.displayName).tag($0) }
            }
        }
    }

    private var restartSheet: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("New start date", selection: $newStartDate, displayedComponents: .date)
                    Button("Use next Monday") {
                        newStartDate = Date.now.startOfWeekMonday().adding(days: 7)
                    }
                } footer: {
                    Text("Your logs are kept. Program days are recalculated from the new start date; the split follows the weekday (Monday = Push).")
                }
            }
            .navigationTitle("Restart Program")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showRestartConfirm = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Restart") {
                        viewModel.restartProgram(from: newStartDate)
                        showRestartConfirm = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    /// Binds a minutes-after-midnight reminder field to a `Date` for DatePicker.
    private func minutesBinding(_ keyPath: WritableKeyPath<ReminderSettings, Int>) -> Binding<Date> {
        Binding(
            get: { Date.at(minutes: viewModel.reminders[keyPath: keyPath]) },
            set: { viewModel.reminders[keyPath: keyPath] = $0.minutesFromMidnight }
        )
    }
}

/// Saves the profile whenever an editable goal/target changes.
private struct ProfileAutosave: ViewModifier {
    let profile: UserProfile
    let save: () -> Void

    func body(content: Content) -> some View {
        content
            .onChange(of: profile.goalWeightKg) { _, _ in save() }
            .onChange(of: profile.goalWaistCm) { _, _ in save() }
            .onChange(of: profile.targetDate) { _, _ in save() }
            .onChange(of: profile.calorieTarget) { _, _ in save() }
            .onChange(of: profile.proteinTarget) { _, _ in save() }
            .onChange(of: profile.carbsTarget) { _, _ in save() }
            .onChange(of: profile.fatTarget) { _, _ in save() }
            .onChange(of: profile.waterGoalMl) { _, _ in save() }
            .onChange(of: profile.sleepGoalHours) { _, _ in save() }
            .onChange(of: profile.stepGoal) { _, _ in save() }
            .onChange(of: profile.kneePainMode) { _, _ in save() }
    }
}

#Preview("Profile") {
    ProfileScreen()
        .environment(AppContainer.preview())
        .preferredColorScheme(.dark)
}
