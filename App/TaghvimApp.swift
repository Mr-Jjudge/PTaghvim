import SwiftUI

@main
struct TaghvimApp: App {
    @AppStorage("theme") private var theme = "system"
    // برای عکس‌گرفتن خودکار: -tab N
    @State private var tab = UserDefaults.standard.integer(forKey: "tab")

    init() {
        #if DEBUG
        // داده‌ی آزمایشی فقط با -demo YES
        if UserDefaults.standard.bool(forKey: "demo") {
            let samples = [
                Memorial(title: "سالگرد نمونه", kind: "سالگرد درگذشت", lunar: true, month: 7, day: 27, lead: 3),
                Memorial(title: "تولد نمونه", kind: "تولد", lunar: false, month: 10, day: 10, lead: 1),
                Memorial(title: "سال خمسی نمونه", kind: "سال خمسی", lunar: true, month: 9, day: 1, lead: 7)]
            UserDefaults.standard.set(try? JSONEncoder().encode(samples), forKey: "memorials")
            UserDefaults.standard.set(5, forKey: "qadaFasts")
        }
        #endif
        if let tab = UIFont(name: "Vazirmatn-Medium", size: 11) {
            UITabBarItem.appearance().setTitleTextAttributes([.font: tab], for: .normal)
            UINavigationBar.appearance().titleTextAttributes = [.font: tab.withSize(17)]
            UINavigationBar.appearance().largeTitleTextAttributes = [.font: tab.withSize(32)]
        }
    }

    var body: some Scene {
        WindowGroup {
            TabView(selection: $tab) {
                MonthView().tag(0).tabItem { Label("تقویم", systemImage: "calendar") }
                ConverterView().tag(1).tabItem { Label("تبدیل تاریخ", systemImage: "arrow.left.arrow.right") }
                MemorialsView().tag(2).tabItem { Label("تاریخ‌های من", systemImage: "heart.text.square") }
                RemindersView().tag(3).tabItem { Label("یادآورها", systemImage: "bell") }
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
