import SwiftUI

@main
struct TaghvimApp: App {
    @AppStorage("theme") private var theme = "system"
    var body: some Scene {
        WindowGroup {
            TabView {
                MonthView().tabItem { Label("تقویم", systemImage: "calendar") }
                ConverterView().tabItem { Label("تبدیل تاریخ", systemImage: "arrow.left.arrow.right") }
                RemindersView().tabItem { Label("یادآورها", systemImage: "bell") }
            }
            .tint(accent)
            .preferredColorScheme(theme == "dark" ? .dark : theme == "light" ? .light : nil)
            .environment(\.layoutDirection, .rightToLeft)
            .environment(\.locale, Locale(identifier: "fa_IR"))
        }
    }
}
