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
        f.locale = Locale(identifier: id == .gregorian ? "en_GB" : "fa_IR")
        f.dateFormat = format
        return f.string(from: self)
    }
}

struct Occasion: Hashable { let title: String; let holiday: Bool }

enum Occasions {
    // کلید: ماه * 100 + روز. همه تعطیل رسمی‌اند؛ هر سال با تقویم رسمی تطبیق دهید.
    static let solar: [Int: String] = [
        101: "نوروز", 102: "عید نوروز", 103: "عید نوروز", 104: "عید نوروز",
        112: "روز جمهوری اسلامی", 113: "روز طبیعت", 314: "رحلت امام خمینی",
        315: "قیام ۱۵ خرداد", 1122: "پیروزی انقلاب اسلامی", 1229: "ملی شدن صنعت نفت"]
    static let lunar: [Int: String] = [
        109: "تاسوعا", 110: "عاشورا", 220: "اربعین", 228: "رحلت پیامبر و شهادت امام حسن",
        308: "شهادت امام عسکری", 317: "میلاد پیامبر و امام صادق", 603: "شهادت حضرت فاطمه",
        713: "ولادت امام علی", 727: "مبعث", 815: "نیمه شعبان", 921: "شهادت امام علی",
        1001: "عید فطر", 1002: "تعطیل عید فطر", 1025: "شهادت امام صادق",
        1210: "عید قربان", 1218: "عید غدیر"]

    static func on(_ date: Date) -> [Occasion] {
        var result: [Occasion] = []
        let s = Calendar.shamsi.dateComponents([.month, .day], from: date)
        if let t = solar[s.month! * 100 + s.day!] { result.append(Occasion(title: t, holiday: true)) }
        let hijri = Calendar(identifier: .islamicUmmAlQura)
        let l = hijri.dateComponents([.month, .day], from: date)
        if let t = lunar[l.month! * 100 + l.day!] { result.append(Occasion(title: t, holiday: true)) }
        // شهادت امام رضا: آخرین روز صفر
        let next = hijri.date(byAdding: .day, value: 1, to: date)!
        if l.month == 2 && hijri.component(.month, from: next) == 3 {
            result.append(Occasion(title: "شهادت امام رضا", holiday: true))
        }
        return result
    }
}

let accent = Color(red: 0.05, green: 0.45, blue: 0.50) // فیروزه‌ای
