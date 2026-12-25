import SwiftUI

struct MonthView: View {
    @State private var selected = Date()
    @AppStorage("theme") private var theme = "system"
    private let cal = Calendar.shamsi
    private var start: Date { cal.dateInterval(of: .month, for: selected)!.start }
    private var length: Int { cal.range(of: .day, in: .month, for: start)!.count }
    private var days: [Date?] {
        let blanks = cal.component(.weekday, from: start) % 7 // شنبه = ۰
        return Array(repeating: nil, count: blanks)
            + (0..<length).map { cal.date(byAdding: .day, value: $0, to: start) }
    }

    // ماه‌های میلادی و قمری متناظر با این ماه
    private var subtitle: String {
        let end = cal.date(byAdding: .day, value: length - 1, to: start)!
        var text = [start.text(.gregorian, "MMMM"), end.text(.gregorian, "MMMM y")].joined(separator: " – ")
        let lunar = [start, end].compactMap { IranLunar.from($0).map { IranLunar.names[$0.month - 1] } }
        if lunar.count == 2 { text += "  |  " + lunar.joined(separator: " – ") }
        return text
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                    ForEach(["ش", "ی", "د", "س", "چ", "پ", "ج"], id: \.self) {
                        Text($0).font(.caption).foregroundStyle(.secondary)
                    }
                    ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                        if let day { cell(day) } else { Color.clear.frame(height: 48) }
                    }
                }
                .contentShape(Rectangle())
                .simultaneousGesture(DragGesture(minimumDistance: 30).onEnded { value in
                    let w = value.translation.width
                    if abs(w) > abs(value.translation.height) { move(w > 0 ? 1 : -1) }
                })
                details
            }
            .padding()
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            HStack {
                Button { move(-1) } label: { Image(systemName: "chevron.backward").frame(width: 44, height: 44) }
                    .accessibilityLabel("ماه قبل")
                Spacer()
                Text(start.text(.persian, "MMMM y")).font(.title.bold())
                Spacer()
                Button { move(1) } label: { Image(systemName: "chevron.forward").frame(width: 44, height: 44) }
                    .accessibilityLabel("ماه بعد")
            }
            Text(subtitle).font(.footnote).foregroundStyle(.secondary)
            HStack {
                Button("امروز") { selected = Date() }.buttonStyle(.bordered)
                Spacer()
                Menu {
                    Picker("حالت نمایش", selection: $theme) {
                        Text("خودکار").tag("system")
                        Text("روز").tag("light")
                        Text("شب").tag("dark")
                    }
                } label: {
                    Image(systemName: "circle.lefthalf.filled").frame(width: 44, height: 44)
                }
                .accessibilityLabel("حالت نمایش")
            }
        }
    }

    private var details: some View {
        VStack(spacing: 10) {
            card {
                Text(selected.text(.persian, "EEEE d MMMM y")).font(.headline)
                Text("\(IranLunar.text(selected))  |  \(selected.text(.gregorian))")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            ForEach(Occasions.on(selected), id: \.self) { item in
                card {
                    Text(item.title)
                    if item.holiday {
                        Text("تعطیل").font(.caption.bold()).foregroundStyle(.red)
                    }
                }
            }
        }
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4, content: content)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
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
            .background(isSelected ? Color(red: 0.05, green: 0.45, blue: 0.50) : .clear,
                        in: RoundedRectangle(cornerRadius: 10))
            .overlay { if cal.isDateInToday(day) { RoundedRectangle(cornerRadius: 10).stroke(accent, lineWidth: 2) } }
        }
        .buttonStyle(.plain)
    }
}
