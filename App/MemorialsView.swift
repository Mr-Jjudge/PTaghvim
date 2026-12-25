import SwiftUI
import UserNotifications

struct MemorialsView: View {
    @AppStorage("memorials") private var data = Data()
    @AppStorage("qadaFasts") private var qada = 0
    @State private var adding = false

    private var rows: [(item: Memorial, next: Date?)] {
        Memorial.load(data).map { ($0, $0.upcoming(1).first) }
            .sorted { ($0.1 ?? .distantFuture) < ($1.1 ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("روزه‌ی قضا") {
                    Stepper("باقی‌مانده: \(qada.fa) روز", value: $qada, in: 0...3650)
                }
                Section("تاریخ‌های مهم") {
                    if rows.isEmpty { Text("سالگرد، تولد یا سال خمسی خود را اضافه کنید.").foregroundStyle(.secondary) }
                    ForEach(rows, id: \.item.id) { row in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(row.item.title)
                            Text("\(row.item.kind) · \(row.item.lunar ? "قمری" : "شمسی")")
                                .font(.app(12)).foregroundStyle(.secondary)
                            Text(when(row.next)).font(.app(13)).foregroundStyle(accent)
                        }
                    }
                    .onDelete(perform: delete)
                }
            }
            .navigationTitle("تاریخ‌های من")
            .toolbar { Button("افزودن") { adding = true } }
            .sheet(isPresented: $adding) {
                AddMemorial { item in Task { await add(item) } }
                    .environment(\.layoutDirection, .rightToLeft)
                    .environment(\.font, .app(17))
            }
        }
    }

    private func when(_ date: Date?) -> String {
        guard let date else { return "در انتظار تقویم سال‌های بعد" }
        let days = Calendar.shamsi.dateComponents([.day], from: Calendar.shamsi.startOfDay(for: Date()),
                                                  to: Calendar.shamsi.startOfDay(for: date)).day!
        return date.text(.persian) + " · " + (days == 0 ? "امروز" : "\(days.fa) روز مانده")
    }

    private func add(_ item: Memorial) async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        save(Memorial.load(data) + [item])
        await Memorial.reschedule()
    }

    private func delete(_ offsets: IndexSet) {
        let ids = Set(offsets.map { rows[$0].item.id })
        save(Memorial.load(data).filter { !ids.contains($0.id) })
        Task { await Memorial.reschedule() }
    }

    private func save(_ list: [Memorial]) { data = (try? JSONEncoder().encode(list)) ?? data }
}

struct AddMemorial: View {
    let onSave: (Memorial) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var kind = "سالگرد درگذشت"
    @State private var lunar = true
    @State private var month = 1
    @State private var day = 1
    @State private var lead = 3

    private var months: [String] {
        if lunar { return IranLunar.names }
        let f = DateFormatter()
        f.calendar = .shamsi
        f.locale = Locale(identifier: "fa_IR")
        return f.monthSymbols
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("عنوان (مثلاً سالگرد پدربزرگ)", text: $title)
                Picker("نوع", selection: $kind) {
                    ForEach(["سالگرد درگذشت", "تولد", "ازدواج", "سال خمسی", "زکات", "نذر", "دیگر"], id: \.self) { Text($0) }
                }
                Picker("تقویم", selection: $lunar) {
                    Text("قمری").tag(true)
                    Text("شمسی").tag(false)
                }.pickerStyle(.segmented)
                Picker("ماه", selection: $month) {
                    ForEach(1...12, id: \.self) { Text(months[$0 - 1]).tag($0) }
                }
                Picker("روز", selection: $day) {
                    ForEach(1...31, id: \.self) { Text($0.fa).tag($0) }
                }
                Picker("یادآوری زودتر", selection: $lead) {
                    ForEach([0, 1, 3, 7], id: \.self) { Text($0 == 0 ? "همان روز" : "\($0.fa) روز قبل").tag($0) }
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("انصراف") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("ذخیره") {
                        onSave(Memorial(title: title, kind: kind, lunar: lunar, month: month,
                                        day: lunar ? min(day, 30) : day, lead: lead))
                        dismiss()
                    }.disabled(title.isEmpty)
                }
            }
        }
    }
}
