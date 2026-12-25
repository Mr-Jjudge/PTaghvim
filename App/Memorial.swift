import Foundation
import UserNotifications

struct Memorial: Codable, Identifiable {
    var id = UUID()
    var title: String
    var kind: String
    var lunar: Bool
    var month, day: Int
    var lead: Int // چند روز زودتر یادآوری شود

    func matches(_ date: Date) -> Bool {
        let cal = Calendar.shamsi
        let tomorrow = cal.date(byAdding: .day, value: 1, to: date)!
        let m: Int, d: Int, next: Int
        if lunar {
            guard let l = IranLunar.from(date) else { return false }
            (m, d, next) = (l.month, l.day, IranLunar.from(tomorrow)?.month ?? l.month)
        } else {
            (m, d, next) = (cal.component(.month, from: date), cal.component(.day, from: date),
                            cal.component(.month, from: tomorrow))
        }
        // اگر ماه روز ۳۰ نداشته باشد، روز آخر ماه حساب می‌شود
        return m == month && (d == day || (d < day && next != m))
    }

    // برای تاریخ قمری فقط تا پایان جدول جواب می‌دهد
    func upcoming(_ count: Int) -> [Date] {
        let cal = Calendar.shamsi
        let today = cal.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!
        var found: [Date] = []
        for offset in 0..<800 where found.count < count {
            let date = cal.date(byAdding: .day, value: offset, to: today)!
            if matches(date) { found.append(date) }
        }
        return found
    }

    static func load(_ data: Data) -> [Memorial] {
        (try? JSONDecoder().decode([Memorial].self, from: data)) ?? []
    }

    // iOS حداکثر ۶۴ اعلان در صف نگه می‌دارد؛ ۳۰ تای نزدیک‌تر ثبت می‌شود
    static func reschedule() async {
        let center = UNUserNotificationCenter.current()
        let old = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix("mem-") }
        center.removePendingNotificationRequests(withIdentifiers: old)

        var planned: [(Date, String, String)] = []
        for item in load(UserDefaults.standard.data(forKey: "memorials") ?? Data()) {
            for (n, date) in item.upcoming(2).enumerated() {
                for lead in Set([0, item.lead]) {
                    let day = Calendar.current.date(byAdding: .day, value: -lead, to: date)!
                    let fire = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: day)!
                    if fire > Date() {
                        let body = lead == 0 ? "امروز است" : "\(lead.fa) روز دیگر"
                        planned.append((fire, "mem-\(item.id)-\(n)-\(lead)", item.title + "\n" + body))
                    }
                }
            }
        }
        for (fire, id, text) in planned.sorted(by: { $0.0 < $1.0 }).prefix(30) {
            let content = UNMutableNotificationContent()
            content.title = "ماهک"
            content.body = text
            content.sound = .default
            let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            try? await center.add(UNNotificationRequest(identifier: id, content: content,
                trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)))
        }
    }
}

extension Int {
    var fa: String { formatted(.number.locale(Locale(identifier: "fa_IR"))) }
}
