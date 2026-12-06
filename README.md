# Fit30

Fit30 is a 30-day iPhone app for losing fat and building muscle. It is written in SwiftUI for iOS 18+ and comes with an Apple Watch app and Home/Lock Screen widgets. Everything is stored on the device with SwiftData and works offline.

**This build is set up for:** a 28-year-old man, 183 cm, 95 kg → 75 kg, waist goal 90 cm, with **G6PD deficiency** and a **knee injury**. Equipment: adjustable bench, dumbbells, pull-up bar, yoga mat. You can change all of this in Profile.

> Fit30 gives general fitness and nutrition information. It is not medical advice.

---

## เริ่มต้นใช้งาน (Quick start)

1. ติดตั้ง **Xcode 16 ขึ้นไป** (โปรเจกต์ใช้ synchronized folders ของ Xcode 16)
2. เปิด `Fit30.xcodeproj`
3. ทุก target (Fit30, Fit30Widgets, Fit30Watch, Fit30Tests) → *Signing & Capabilities* → เลือก Team
   - หรือสร้างโปรเจกต์ใหม่พร้อม Team: `python3 Tools/generate_xcodeproj.py --team ABCDE12345 --bundle-prefix com.yourname`
4. ถ้าเปลี่ยน bundle prefix ต้องเปลี่ยน App Group ให้ตรงกันด้วย:
   - `Shared/AppGroup.swift` → `AppGroup.identifier`
   - `Config/*.entitlements` → `com.apple.security.application-groups`
5. เลือก scheme **Fit30** → Run บน iPhone/Simulator (iOS 18+). แอป Watch ถูกฝังมากับแอปหลัก ส่วน scheme **Fit30Watch** ใช้รันบน Watch โดยตรง
6. ⌘U รัน unit tests (Swift Testing)

Capabilities ที่ต้องเปิดใน Developer account: **HealthKit** (app + watch) และ **App Groups** (`group.com.fit30.app`, ใช้ทั้ง 3 targets)

---

## Features

| # | Feature | Where |
|---|---------|-------|
| 1 | Dashboard: Apple Fitness-style rings, daily score, current/goal weight, calories and protein remaining, water and sleep progress, today's workout and meals, streak, completion %, motivation quote | `Features/Dashboard` |
| 2 | 30-day program (Mon Push · Tue Pull · Wed Legs · Thu Cardio · Fri Upper · Sat Full Body · Sun Recovery). Each exercise has sets, reps, rest, recommended dumbbell weight, an animation placeholder, instructions, common mistakes, a knee alternative, kcal, duration, difficulty and a checkbox | `Data/ExerciseLibrary*`, `Data/WorkoutTemplates`, `Features/Workout` |
| 3 | Progressive overload: W1 4×10 → W2 4×12 → W3 +2.5 kg 4×10 → W4 4×12 at the new weight, plus personal "increase dumbbell" advice when a set felt easy | `Services/Program/ProgressiveOverloadEngine` |
| 4 | Nutrition: 52 recipes generated into 30 different daily plans, each within 2,200–2,400 kcal, 170–190 g protein, 180–220 g carbs and 60–70 g fat. Meals can be replaced or favourited, and there is a shopping list | `Data/MealLibrary*`, `Services/Nutrition`, `Features/Nutrition` |
| 5 | Water tracker: 3.5–4.0 L goal, 250/500/750/1000 ml buttons, animated bottle, reminders with "+250/+500 ml" actions | `Features/Water` |
| 6 | Sleep tracker: 7.5–8 h goal, bedtime/wake time, sleep score, import from Apple Health | `Features/Sleep` |
| 7 | Progress: weight, body fat, waist, chest, arm, thigh, hip, neck, BMI, weekly photos, charts, month-over-month comparison | `Features/Progress` |
| 8 | Calendar: workout, meals, water goal, sleep goal and weight log for each day | `Features/Calendar` |
| 9 | Analytics: weight, waist, protein, calories, workout volume, strength progress | `Features/Analytics` |
| 10 | Motivation: XP, levels, 19 badges, streaks, confetti | `Features/Motivation`, `Services/Gamification` |
| 11 | Notifications: workout, meals, water, wind-down, Sunday weekly review | `Services/Notifications` |
| 12 | Apple Health: reads steps, active kcal, heart rate, weight and sleep; writes workouts, weight, water, nutrition and sleep | `Services/Health` |
| 13 | Apple Watch: workout timer with live heart rate (HKWorkoutSession), rest timer, water logging (queued while offline), heart rate | `Fit30Watch/` |
| 14 | Widgets: Workout, Water (interactive +ml buttons) and Calories, in Home and Lock Screen sizes | `Fit30Widgets/` |
| 15–16 | Offline-first SwiftData store with a versioned schema and migration plan | `Models/Persistence` |
| 23 | Smart recommendations: a 2-week plateau triggers −100–150 kcal, +2,000 steps and more protein; an exercise that felt easy triggers "increase dumbbell" | `Services/Recommendation` |
| 24 | Knee safety: no jumping, no burpees, squats stop at bench height, no kneeling, alternatives everywhere, Knee Pain Mode | `Services/Safety/InjurySafetyService` |
| 25 | G6PD safety: no fava beans, legume/soy-free meals, a warning is shown every time the Supplements screen opens, unsafe supplements are never recommended | `Services/Safety/G6PDSafetyService`, `Data/SupplementLibrary` |

## Architecture

```
SwiftUI Views ──▶ @Observable @MainActor ViewModels ──▶ Repository protocols ──▶ SwiftData (ModelContext)
                                     │
                                     └──▶ pure Services (program, overload, meals, safety, scoring, recommendations)
AppContainer (composition root / DI) is injected with .environment(container)
```

- **SwiftUI + Observation** (`@Observable`), **MVVM**, **async/await**
- **Repository pattern:** protocols in `Repositories/Repositories.swift`, SwiftData implementations in `SwiftDataRepositories.swift`
- **Dependency injection:** `App/AppContainer.swift`. `AppContainer.preview()` gives an in-memory store seeded with 9 days of sample data, used by previews and tests.
- **Pure domain layer:** `Models/Domain`, `Data`, and most of `Services` have no UI or SwiftData dependencies, so they can be tested on their own.
- **Shared/:** code compiled into the app, the widgets and the watch (App Group snapshot, deep links, WatchConnectivity keys, colours).
- **Cross-screen refresh:** every write calls `container.notifyDataChanged()`. Screens refresh with `.onChange(of: container.dataVersion)`, and the widget/watch snapshot is republished.

### Folder structure

```
Fit30/
├── Fit30.xcodeproj            ← generated by Tools/generate_xcodeproj.py
├── project.yml                ← XcodeGen alternative
├── Config/                    ← Info.plists + entitlements (app, widgets, watch)
├── Shared/                    ← app + widgets + watch
├── Fit30/
│   ├── App/                   ← Fit30App, RootView (TabView), AppContainer
│   ├── Core/                  ← Theme (design tokens, glass cards, button styles), extensions, haptics, logging
│   ├── Components/            ← ActivityRings, WaterBottle, Confetti, StatTile, MacroProgressBar, …
│   ├── Models/
│   │   ├── Domain/            ← Exercise, WorkoutProgram, Nutrition, Supplement, Motivation, Insights, BodyMath
│   │   ├── SwiftData/         ← UserProfile, WorkoutLog/ExerciseLog, MealLog, WaterEntry, SleepEntry, BodyMeasurement, ProgressPhoto, …
│   │   └── Persistence/       ← VersionedSchema, migration plan, #Predicate definitions
│   ├── Data/                  ← exercise library, split templates, 52 recipes, supplements, achievements, quotes
│   ├── Services/              ← Program, Nutrition, Safety, Health, Notifications, Recommendation, Scoring, Gamification, Sync
│   ├── Repositories/
│   ├── Features/              ← Dashboard, Workout, Nutrition, Water, Sleep, Progress, Calendar, Analytics, Motivation, Profile, Onboarding
│   ├── Resources/             ← Assets.xcassets (AppIcon, AccentColor #FF6B00), PrivacyInfo.xcprivacy
│   └── Preview Content/       ← SampleData
├── Fit30Widgets/
├── Fit30Watch/
├── Fit30Tests/                ← Swift Testing suites
└── Tools/                     ← typecheck harness, logic checks, project and icon generators
```

## Verifying without Xcode

When Xcode isn't installed, the Command Line Tools can still check the code:

```bash
python3 Tools/typecheck.py app       # type-check the iOS app against the macOS SDK using shims
python3 Tools/typecheck.py widgets
python3 Tools/typecheck.py watch
python3 Tools/typecheck.py logic     # 1,100+ rule checks: no jumping, overload weeks, knee mode, 30 meal plans in range, G6PD, plateau …
python3 Tools/typecheck.py tests     # runs the pure Fit30Tests suites with Swift Testing
```

The harness copies the sources and rewrites `@Model`, `#Predicate` and `#Preview`, because the Command Line Tools ship without those macro plugins. It also adds no-op stand-ins for iOS-only APIs. A real Xcode build is still the final check.

## Customising

- **Exercises:** `Data/ExerciseLibrary*.swift`. Every exercise that loads the knee must have `kneeAlternativeID`, and `logic` checks enforce this.
- **Weekly split / volume:** `Data/WorkoutTemplates.swift`
- **Recipes:** `Data/MealLibrary+*.swift`. After editing, run `python3 Tools/typecheck.py logic` to confirm all 30 days still hit the macro targets.
- **Targets:** Profile → Daily Targets. Defaults are 2,300 kcal, 180 g protein, 200 g carbs, 65 g fat, 3.75 L water and 7.75 h sleep.
- **App icon:** `swift Tools/generate_icon.swift Fit30/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`

## Exercise media

`ExerciseMediaPlaceholder` shows an animated SF Symbol for now. To use real animations, swap it for a video or Lottie view keyed by `exercise.id`. The call sites stay the same.
