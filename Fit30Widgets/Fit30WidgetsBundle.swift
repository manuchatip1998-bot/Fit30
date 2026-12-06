//
//  Fit30WidgetsBundle.swift
//  Fit30Widgets
//
//  Home Screen + Lock Screen widgets: Workout Progress, Water, Calories.
//  Data comes from the App Group snapshot written by the iOS app.
//

import SwiftUI
import WidgetKit

@main
struct Fit30WidgetsBundle: WidgetBundle {
    var body: some Widget {
        WorkoutProgressWidget()
        WaterWidget()
        CaloriesWidget()
    }
}
