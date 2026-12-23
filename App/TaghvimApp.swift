import SwiftUI

@main
struct TaghvimApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                MonthView().tabItem { Label("تقویم", systemImage: "calendar") }
                ConverterView().tabItem { Label("تبدیل تاریخ", systemImage: "arrow.left.arrow.right") }
                RemindersView().tabItem { Label("یادآورها", systemImage: "bell") }
            }
            .tint(accent)
            .environment(\.layoutDirection, .rightToLeft)
            .environment(\.locale, Locale(identifier: "fa_IR"))
        }
    }
}
