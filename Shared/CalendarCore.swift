import SwiftUI

extension Calendar {
    static let shamsi: Calendar = {
        var c = Calendar(identifier: .persian)
        c.locale = Locale(identifier: "fa_IR")
        c.firstWeekday = 7
        return c
    }()
}

extension Date {
    func text(_ id: Calendar.Identifier, _ format: String = "d MMMM y") -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: id)
        f.locale = Locale(identifier: "fa_IR") // اعداد فارسی
        f.dateFormat = format
        return f.string(from: self)
    }
}

struct Occasion: Hashable { let title: String; let holiday: Bool }

// داده: github.com/persian-calendar/events (مجوز CC0)
struct Event: Decodable {
    let calendar, rule, title: String
    let month: Int
    let day, year, nth, weekday: Int?
    let holiday: Bool
}

enum Occasions {
    static let events: [Event] = {
        guard let url = Bundle.main.url(forResource: "events", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Event].self, from: data)) ?? []
    }()

    private struct Parts { let year, month, day: Int }

    private static func parts(_ date: Date, _ calendar: String) -> Parts? {
        if calendar == "Hijri" {
            return IranLunar.from(date).map { Parts(year: $0.year, month: $0.month, day: $0.day) }
        }
        let cal = calendar == "Persian" ? Calendar.shamsi : Calendar(identifier: .gregorian)
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return Parts(year: c.year!, month: c.month!, day: c.day!)
    }

    private static func matches(_ e: Event, _ date: Date) -> Bool {
        func shifted(_ n: Int) -> Date { Calendar.shamsi.date(byAdding: .day, value: n, to: date)! }
        // شنبه = ۰ و جمعه = ۶
        let weekday = Calendar.shamsi.component(.weekday, from: date) % 7
        if e.rule == "nth day from" {
            guard let p = parts(shifted(1 - (e.nth ?? 1)), e.calendar) else { return false }
            return p.month == e.month && p.day == e.day
        }
        guard let p = parts(date, e.calendar), p.month == e.month else { return false }
        switch e.rule {
        case "simple": return p.day == e.day
        case "single event": return p.year == e.year && p.day == e.day
        case "end of month":
            guard let next = parts(shifted(1), e.calendar) else { return false }
            return next.month != e.month
        case "nth weekday of month":
            return weekday == e.weekday && (p.day - 1) / 7 + 1 == e.nth
        case "last weekday of month":
            // در پایان جدول قمری نتیجه‌ای نشان داده نمی‌شود
            guard let next = parts(shifted(7), e.calendar) else { return false }
            return weekday == e.weekday && next.month != e.month
        default: return false
        }
    }

    static func on(_ date: Date) -> [Occasion] {
        events.filter { matches($0, date) }
            .map { Occasion(title: $0.title, holiday: $0.holiday) }
            .sorted { $0.holiday && !$1.holiday }
    }
}

// فیروزه‌ای؛ در حالت شب روشن‌تر
let accent = Color(UIColor { traits in
    traits.userInterfaceStyle == .dark
        ? UIColor(red: 0.30, green: 0.75, blue: 0.80, alpha: 1)
        : UIColor(red: 0.05, green: 0.45, blue: 0.50, alpha: 1)
})

extension Font {
    static func app(_ size: CGFloat) -> Font { .custom("Vazirmatn-Medium", size: size) }
}
