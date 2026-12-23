import SwiftUI

struct ConverterView: View {
    enum Source: String, CaseIterable { case shamsi = "شمسی", miladi = "میلادی", ghamari = "قمری"
        var id: Calendar.Identifier { self == .shamsi ? .persian : self == .miladi ? .gregorian : .islamicUmmAlQura }
    }
    @State private var source = Source.shamsi
    @State private var date = Date()

    var body: some View {
        Form {
            Picker("تاریخ ورودی", selection: $source) {
                ForEach(Source.allCases, id: \.self) { Text($0.rawValue) }
            }.pickerStyle(.segmented)
            DatePicker("تاریخ", selection: $date, displayedComponents: .date)
                .datePickerStyle(.wheel).labelsHidden()
                .environment(\.calendar, Calendar(identifier: source.id))
                .id(source)
            LabeledContent("شمسی", value: date.text(.persian))
            LabeledContent("میلادی", value: date.text(.gregorian))
            LabeledContent("قمری", value: date.text(.islamicUmmAlQura))
        }
    }
}
