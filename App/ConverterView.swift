import SwiftUI

struct ConverterView: View {
    enum Source: String, CaseIterable { case shamsi = "شمسی", miladi = "میلادی", ghamari = "قمری"
        var id: Calendar.Identifier { self == .miladi ? .gregorian : .persian }
    }
    @State private var source = Source.shamsi
    @State private var date = Date()
    @State private var month = 0
    @State private var day = 1

    var body: some View {
        Form {
            Picker("تاریخ ورودی", selection: $source) {
                ForEach(Source.allCases, id: \.self) { Text($0.rawValue) }
            }.pickerStyle(.segmented)
            if source == .ghamari {
                Picker("ماه", selection: $month) {
                    ForEach(IranLunar.starts.indices, id: \.self) { i in
                        Text("\(IranLunar.names[IranLunar.starts[i].1 - 1]) \(IranLunar.starts[i].0.formatted(.number.grouping(.never).locale(Locale(identifier: "fa_IR"))))")
                    }
                }
                Picker("روز", selection: $day) {
                    ForEach(1...IranLunar.length(month), id: \.self) { Text($0.formatted(.number.locale(Locale(identifier: "fa_IR")))) }
                }
            } else {
                DatePicker("تاریخ", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.wheel).labelsHidden()
                    .environment(\.calendar, Calendar(identifier: source.id))
                    .id(source)
            }
            LabeledContent("شمسی", value: date.text(.persian))
            LabeledContent("میلادی", value: date.text(.gregorian))
            LabeledContent("قمری", value: IranLunar.text(date))
        }
        .onChange(of: month) { day = min(day, IranLunar.length(month)); update() }
        .onChange(of: day) { update() }
        .onChange(of: source) { if source == .ghamari { update() } }
    }

    private func update() { date = IranLunar.date(index: month, day: day) }
}
