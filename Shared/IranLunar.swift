import Foundation

struct LunarDate { let year, month, day: Int }

// آغاز ماه‌های قمری به تقویم ایران (۱۴۰۵ و ۱۴۰۶). منبع: pasoon.ir
enum IranLunar {
    static let names = ["محرم", "صفر", "ربیع‌الاول", "ربیع‌الثانی", "جمادی‌الاول", "جمادی‌الثانی",
                        "رجب", "شعبان", "رمضان", "شوال", "ذیقعده", "ذیحجه"]

    // (سال قمری، ماه قمری، سال شمسی، ماه شمسی، روز شمسی)
    static let starts: [(Int, Int, Int, Int, Int)] = [
        (1447,10,1405,1,1), (1447,11,1405,1,30), (1447,12,1405,2,28), (1448,1,1405,3,26),
        (1448,2,1405,4,25), (1448,3,1405,5,23), (1448,4,1405,6,22), (1448,5,1405,7,20),
        (1448,6,1405,8,20), (1448,7,1405,9,20), (1448,8,1405,10,20), (1448,9,1405,11,19),
        (1448,10,1405,12,19), (1448,11,1406,1,19), (1448,12,1406,2,18), (1449,1,1406,3,16),
        (1449,2,1406,4,15), (1449,3,1406,5,13), (1449,4,1406,6,12), (1449,5,1406,7,10),
        (1449,6,1406,8,10), (1449,7,1406,9,9), (1449,8,1406,10,9), (1449,9,1406,11,8),
        (1449,10,1406,12,8)]

    static func shamsi(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.shamsi.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    static func start(_ i: Int) -> Date { shamsi(starts[i].2, starts[i].3, starts[i].4) }

    static func from(_ date: Date) -> LunarDate? {
        let s = Calendar.shamsi.dateComponents([.year, .month, .day], from: date)
        guard s.year == 1405 || s.year == 1406,
              let i = starts.indices.last(where: { (starts[$0].2, starts[$0].3, starts[$0].4) <= (s.year!, s.month!, s.day!) })
        else { return nil }
        let noon = shamsi(s.year!, s.month!, s.day!)
        let passed = Calendar.shamsi.dateComponents([.day], from: start(i), to: noon).day!
        return LunarDate(year: starts[i].0, month: starts[i].1, day: passed + 1)
    }

    // تعداد روزهای موجود در جدول برای هر ماه
    static func length(_ i: Int) -> Int {
        let end = i + 1 < starts.count ? start(i + 1)
            : Calendar.shamsi.date(byAdding: .day, value: 1, to: shamsi(1406, 12, 29))!
        return Calendar.shamsi.dateComponents([.day], from: start(i), to: end).day!
    }

    static func date(index: Int, day: Int) -> Date {
        Calendar.shamsi.date(byAdding: .day, value: day - 1, to: start(index))!
    }

    static func text(_ date: Date) -> String {
        guard let l = from(date) else { return "تاریخ قمری فقط برای ۱۴۰۵ و ۱۴۰۶ موجود است" }
        let f = NumberFormatter()
        f.locale = Locale(identifier: "fa_IR")
        return "\(f.string(for: l.day)!) \(names[l.month - 1]) \(f.string(for: l.year)!)"
    }
}
