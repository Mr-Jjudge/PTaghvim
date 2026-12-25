import SwiftUI

@main
struct TaghvimApp: App {
    @AppStorage("theme") private var theme = "system"
    init() {
        if let tab = UIFont(name: "Vazirmatn-Medium", size: 11) {
            UITabBarItem.appearance().setTitleTextAttributes([.font: tab], for: .normal)
            UINavigationBar.appearance().titleTextAttributes = [.font: tab.withSize(17)]
            UINavigationBar.appearance().largeTitleTextAttributes = [.font: tab.withSize(32)]
        }
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                MonthView().tabItem { Label("تقویم", systemImage: "calendar") }
                ConverterView().tabItem { Label("تبدیل تاریخ", systemImage: "arrow.left.arrow.right") }
                MemorialsView().tabItem { Label("تاریخ‌های من", systemImage: "heart.text.square") }
                RemindersView().tabItem { Label("یادآورها", systemImage: "bell") }
            }
            .tint(accent)
            .task { await Memorial.reschedule() }
            .environment(\.font, .app(17))
            .preferredColorScheme(theme == "dark" ? .dark : theme == "light" ? .light : nil)
            .environment(\.layoutDirection, .rightToLeft)
            .environment(\.locale, Locale(identifier: "fa_IR"))
        }
    }
}
