//
//  iOSShims.swift — TYPECHECK ONLY (never part of the Xcode project)
//
//  No-op macOS stand-ins for iOS-only SwiftUI/UIKit API so the iOS sources can
//  be type-checked with the Command Line Tools macOS SDK.
//

#if os(macOS)
import SwiftUI
import AppKit

typealias UIImage = NSImage

extension NSImage {
    func jpegData(compressionQuality: CGFloat) -> Data? { tiffRepresentation }
    func preparingThumbnail(of size: CGSize) -> NSImage? { self }
}

extension Image {
    init(uiImage: NSImage) { self.init(nsImage: uiImage) }
}

enum UIKeyboardType { case `default`, decimalPad, numberPad, numbersAndPunctuation }

enum NavigationBarItem {
    enum TitleDisplayMode { case automatic, inline, large }
}

struct TextInputAutocapitalization {
    static let never = TextInputAutocapitalization()
    static let words = TextInputAutocapitalization()
    static let sentences = TextInputAutocapitalization()
    static let characters = TextInputAutocapitalization()
}

extension View {
    func keyboardType(_ type: UIKeyboardType) -> some View { self }
    func navigationBarTitleDisplayMode(_ mode: NavigationBarItem.TitleDisplayMode) -> some View { self }
    func textInputAutocapitalization(_ value: TextInputAutocapitalization?) -> some View { self }
    func statusBarHidden(_ hidden: Bool = true) -> some View { self }
    func fullScreenCover<Content: View>(
        isPresented: Binding<Bool>,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss, content: content)
    }
    func fullScreenCover<Item: Identifiable, Content: View>(
        item: Binding<Item?>,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        sheet(item: item, onDismiss: onDismiss, content: content)
    }
}

extension ToolbarItemPlacement {
    static var topBarLeading: ToolbarItemPlacement { .navigation }
    static var topBarTrailing: ToolbarItemPlacement { .primaryAction }
    static var bottomBar: ToolbarItemPlacement { .automatic }
    static var keyboard: ToolbarItemPlacement { .automatic }
}

extension ToolbarPlacement {
    static var tabBar: ToolbarPlacement { .automatic }
    static var navigationBar: ToolbarPlacement { .automatic }
}

extension ListStyle where Self == InsetListStyle {
    static var insetGrouped: InsetListStyle { .inset }
}

struct PageIndexDisplayMode {
    static let never = PageIndexDisplayMode()
    static let always = PageIndexDisplayMode()
    static let automatic = PageIndexDisplayMode()
}

extension TabViewStyle where Self == DefaultTabViewStyle {
    static var page: DefaultTabViewStyle { .automatic }
    static func page(indexDisplayMode: PageIndexDisplayMode) -> DefaultTabViewStyle { .automatic }
    static var verticalPage: DefaultTabViewStyle { .automatic }
}

struct EditButton: View {
    var body: some View { EmptyView() }
}
#endif

import Foundation
/// Replaces `#Predicate` (macro plugin unavailable in Command Line Tools).
func __fit30StubPredicate<T>(of type: T.Type) -> Predicate<T> { fatalError("typecheck stub") }
