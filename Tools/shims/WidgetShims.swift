//
//  WidgetShims.swift — TYPECHECK ONLY (never part of the Xcode project)
//
//  The macOS SDK marks the Lock Screen widget families unavailable. These
//  stand-ins let the iOS widget sources type-check with the macOS SDK.
//

#if os(macOS)
import WidgetKit

extension WidgetFamily {
    static var accessoryCircular: WidgetFamily { .systemSmall }
    static var accessoryRectangular: WidgetFamily { .systemMedium }
    static var accessoryInline: WidgetFamily { .systemLarge }
}
#endif
