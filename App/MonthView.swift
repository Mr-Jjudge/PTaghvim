import SwiftUI

struct MonthView: View {
    @State private var selected = Date()
    private let cal = Calendar.shamsi
    private var start: Date { cal.dateInterval(of: .month, for: selected)!.start }
    private var days: [Date?] {
        let blanks = cal.component(.weekday, from: start) % 7 // شنبه = ۰
        let count = cal.range(of: .day, in: .month, for: start)!.count
        return Array(repeating: nil, count: blanks)
            + (0..<count).map { cal.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        Button("ماه قبل") { move(-1) }
                        Spacer()
                        Text(start.text(.persian, "MMMM y")).font(.title2.bold())
                        Spacer()
                        Button("ماه بعد") { move(1) }
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                        ForEach(["ش", "ی", "د", "س", "چ", "پ", "ج"], id: \.self) {
                            Text($0).font(.caption).foregroundStyle(.secondary)
                        }
                        ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                            if let day { cell(day) } else { Color.clear.frame(height: 48) }
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(selected.text(.persian, "EEEE d MMMM y")).font(.headline)
                        Text(selected.text(.gregorian))
                        Text(selected.text(.islamicUmmAlQura))
                        ForEach(Occasions.on(selected), id: \.self) {
                            Text($0.title).foregroundStyle($0.holiday ? .red : .primary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
            }
            .toolbar { Button("امروز") { selected = Date() } }
        }
    }

    private func move(_ n: Int) { selected = cal.date(byAdding: .month, value: n, to: start)! }

    private func cell(_ day: Date) -> some View {
        let holiday = cal.component(.weekday, from: day) == 6 || Occasions.on(day).contains { $0.holiday }
        let isSelected = cal.isDate(day, inSameDayAs: selected)
        return Button { selected = day } label: {
            VStack(spacing: 2) {
                Text(day.text(.persian, "d")).font(.title3)
                Text(day.text(.gregorian, "d")).font(.caption2).opacity(0.6)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .foregroundStyle(isSelected ? .white : holiday ? .red : .primary)
            .background(isSelected ? accent : .clear, in: RoundedRectangle(cornerRadius: 10))
            .overlay { if cal.isDateInToday(day) { RoundedRectangle(cornerRadius: 10).stroke(accent, lineWidth: 2) } }
        }
        .buttonStyle(.plain)
    }
}
