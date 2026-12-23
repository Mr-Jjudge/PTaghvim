import SwiftUI
import UserNotifications

struct Reminder: Codable, Identifiable { var id = UUID(); var title: String; var date: Date }

struct RemindersView: View {
    @AppStorage("reminders") private var data = Data()
    @State private var title = ""
    @State private var date = Date().addingTimeInterval(3600)
    @State private var denied = false
    private var items: [Reminder] { (try? JSONDecoder().decode([Reminder].self, from: data)) ?? [] }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("عنوان یادآور", text: $title)
                    DatePicker("زمان", selection: $date, in: Date()...)
                        .environment(\.calendar, .shamsi)
                    Button("افزودن یادآور") { Task { await add() } }.disabled(title.isEmpty)
                }
                Section {
                    if items.isEmpty { Text("هنوز یادآوری ندارید.").foregroundStyle(.secondary) }
                    ForEach(items) { r in
                        LabeledContent(r.title, value: r.date.text(.persian, "d MMMM، HH:mm"))
                    }.onDelete(perform: delete)
                }
            }
            .navigationTitle("یادآورها")
            .alert("اعلان‌ها خاموش است. از تنظیمات آیفون روشنش کنید.", isPresented: $denied) {}
        }
    }

    private func add() async {
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else {
            denied = true; return
        }
        let r = Reminder(title: title, date: date)
        let content = UNMutableNotificationContent()
        content.title = r.title
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: r.date)
        let request = UNNotificationRequest(identifier: r.id.uuidString, content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
        guard (try? await center.add(request)) != nil else { return }
        save((items + [r]).sorted { $0.date < $1.date })
        title = ""
    }

    private func delete(_ offsets: IndexSet) {
        var list = items
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: offsets.map { list[$0].id.uuidString })
        list.remove(atOffsets: offsets)
        save(list)
    }

    private func save(_ list: [Reminder]) { data = (try? JSONEncoder().encode(list)) ?? data }
}
